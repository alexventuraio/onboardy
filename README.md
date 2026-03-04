# Onboardy — HR Policy Q&A Assistant

An AI-powered HR policy assistant that uses **Retrieval-Augmented Generation (RAG)** to answer employee questions grounded in actual company policy documents, with source citations.

## How It Works

The core flow has two phases: **ingestion** (processing documents) and **retrieval** (answering questions).

### Phase 1: Document Ingestion

```
User pastes policy text
        |
        v
  PolicyDocument created (status: pending)
        |
        v
  after_create_commit triggers IngestionJob (Solid Queue)
        |
        v
  IngestionService runs:
    1. Splits text into ~2000-char chunks with ~200-char overlap at sentence boundaries
    2. Sends chunks to OpenAI text-embedding-3-small API (batches of 100)
    3. Stores each chunk + its 1536-dimensional embedding vector in PostgreSQL via pgvector
    4. Updates document status to "ready"
```

When a user submits a policy document through the web form, it's saved to the database and a background job is automatically enqueued. The `IngestionService` breaks the document into overlapping chunks (so context isn't lost at boundaries), converts each chunk into a numerical vector representation (embedding) using OpenAI, and stores everything in PostgreSQL. The HNSW index on the embedding column enables fast approximate nearest-neighbor search later.

### Phase 2: Question Answering (RAG)

```
User asks a question
        |
        v
  QaService orchestrates:
    1. Saves user message to conversation
    2. SearchService embeds the question using the same OpenAI model
    3. pgvector finds the 5 most semantically similar chunks (cosine distance)
    4. Builds a grounding prompt with the retrieved chunks as context
    5. Sends context + question to GPT-4o-mini (temp 0.3 for consistency)
    6. Saves the AI response to the conversation
        |
        v
  User sees answer with [Source: Document Title] citations
```

The key insight of RAG is that the AI only answers based on the retrieved context — it doesn't hallucinate from general training data. The system prompt explicitly instructs the model to cite sources and say "I don't know" when the context doesn't contain relevant information.

## Tech Stack

| Component | Technology | Purpose |
|-----------|-----------|---------|
| Framework | Rails 8.1.2 | Web application framework |
| Database | PostgreSQL + pgvector | Data storage + vector similarity search |
| Vector search | `neighbor` gem | Ruby interface to pgvector |
| Embeddings | OpenAI `text-embedding-3-small` | Convert text to 1536-dim vectors |
| LLM | OpenAI `gpt-4o-mini` | Generate grounded answers |
| Background jobs | Solid Queue | Async document processing |
| Frontend | Hotwire (Turbo + Stimulus) | Dynamic UI without a JS framework |
| Styling | Tailwind CSS | Utility-first CSS |

## Architecture

### Database Schema

```
policy_documents
  ├── id, title, content, status (pending/processing/ready/failed), chunks_count
  └── has_many :policy_chunks

policy_chunks
  ├── id, policy_document_id, content, chunk_index, embedding (vector 1536)
  ├── HNSW index on embedding (cosine distance)
  └── belongs_to :policy_document

conversations
  ├── id, title
  └── has_many :messages

messages
  ├── id, conversation_id, role (user/assistant), content
  └── belongs_to :conversation
```

### Key Files

#### Models

- **`app/models/policy_document.rb`** — Represents an uploaded policy. Has an enum for status tracking (`pending` → `processing` → `ready` or `failed`). The `after_create_commit` callback enqueues an `IngestionJob` automatically when a new document is saved.

- **`app/models/policy_chunk.rb`** — A chunk of text from a policy document with its embedding vector. Uses `has_neighbors :embedding` from the `neighbor` gem to enable pgvector similarity search. The `search` scope wraps `nearest_neighbors` with cosine distance.

- **`app/models/conversation.rb`** — A chat session container. Has many messages.

- **`app/models/message.rb`** — A single message in a conversation. Role is either `"user"` or `"assistant"`.

#### Services

- **`app/services/ingestion_service.rb`** — The document processing pipeline:
  - **Chunking**: Splits text into ~2000-character pieces with ~200-character overlap, breaking at sentence boundaries (`.`, `!`, `?`) so chunks don't cut mid-sentence.
  - **Embedding**: Sends chunks to OpenAI's embedding API in batches of 100. Each chunk becomes a 1536-dimensional float vector.
  - **Storage**: Creates `PolicyChunk` records with the text and embedding. Updates the parent document status throughout (pending → processing → ready/failed).

- **`app/services/search_service.rb`** — Semantic search:
  - Embeds the user's query using the same `text-embedding-3-small` model (so query and documents are in the same vector space).
  - Runs `nearest_neighbors` via pgvector to find the top 5 most similar chunks by cosine distance.
  - Includes the parent `PolicyDocument` for citation purposes.

- **`app/services/qa_service.rb`** — RAG orchestration:
  - Saves the user's question as a message.
  - Calls `SearchService` to find relevant chunks.
  - Builds a context string from the chunks, labeling each with its source document title.
  - Sends a system prompt + context + question to `gpt-4o-mini` at temperature 0.3 (low randomness for factual consistency).
  - The system prompt enforces grounding: "answer ONLY from context, cite sources, say you don't know if not found."
  - Saves the AI response as an assistant message.

#### Background Job

- **`app/jobs/ingestion_job.rb`** — Runs `IngestionService` asynchronously via Solid Queue so document processing doesn't block the web request.

#### Controllers

- **`app/controllers/pages_controller.rb`** — Landing page showing document counts (total and ready).

- **`app/controllers/policy_documents_controller.rb`** — CRUD for policy documents. The `create` action saves the document, which triggers the ingestion pipeline automatically.

- **`app/controllers/chats_controller.rb`** — Chat interface. `show` creates or loads a conversation. `ask` processes a question through `QaService` and returns the updated message list via Turbo Stream for a seamless chat experience.

#### Frontend (Stimulus Controllers)

- **`app/javascript/controllers/chat_form_controller.js`** — Manages the chat form UX: disables the input and shows a "Thinking..." spinner on submit, then re-enables and clears the input when the response arrives.

- **`app/javascript/controllers/scroll_bottom_controller.js`** — Auto-scrolls the message container to the bottom when new messages appear, using a `MutationObserver` to detect DOM changes.

## Why These Design Choices

**Why pgvector instead of a dedicated vector DB (Pinecone, Weaviate)?**
Keeps everything in one database. No extra infrastructure, no sync issues, and PostgreSQL's HNSW index is fast enough for thousands of documents.

**Why chunk with overlap?**
A question might be answered by information that spans a chunk boundary. The ~200-character overlap ensures context from the end of one chunk appears at the start of the next, so relevant information isn't missed.

**Why `text-embedding-3-small` instead of `text-embedding-3-large`?**
It's cheaper and faster, with 1536 dimensions vs 3072. For HR policy Q&A the quality difference is negligible.

**Why `gpt-4o-mini` instead of `gpt-4o`?**
Cost-effective for straightforward Q&A grounded in provided context. The grounding prompt constrains the model enough that the larger model doesn't add meaningful accuracy.

**Why temperature 0.3?**
Low enough to produce consistent, factual answers. Not 0.0 because a tiny bit of variation helps with natural-sounding responses.

## Setup

```bash
# Install dependencies
bundle install
yarn install

# Create databases and run migrations
bin/rails db:create db:migrate

# Load Solid Queue schema
bin/rails db:schema:load:queue

# Set OpenAI API key
export OPENAI_API_KEY=sk-your-key-here

# Seed sample HR policies
bin/rails db:seed

# Start the app (web server + Tailwind watcher + Solid Queue via Puma)
bin/dev
```

Visit `http://localhost:3000` to use the app.
