puts "Seeding HR policy documents..."

policies = [
  {
    title: "Paid Time Off (PTO) Policy",
    content: <<~TEXT
      Paid Time Off (PTO) Policy

      Effective Date: January 1, 2025

      1. Overview
      Our company provides paid time off to all eligible employees. PTO can be used for vacation, personal time, or sick leave. We believe in supporting work-life balance and encourage employees to take their full PTO allocation each year.

      2. Eligibility
      All full-time employees are eligible for PTO starting from their first day of employment. Part-time employees working 20 or more hours per week receive prorated PTO benefits.

      3. PTO Accrual Rates
      PTO accrues based on years of continuous service:
      - 0 to 2 years of service: 15 days (120 hours) per year
      - 3 to 5 years of service: 20 days (160 hours) per year
      - 6 to 10 years of service: 25 days (200 hours) per year
      - Over 10 years of service: 30 days (240 hours) per year

      PTO accrues on a per-pay-period basis. New employees begin accruing PTO from their start date.

      4. Requesting PTO
      Employees must submit PTO requests through the HR portal at least 5 business days in advance for planned absences. For unplanned absences (illness, emergency), employees should notify their manager as soon as possible, ideally before the start of the workday.

      Managers are expected to respond to PTO requests within 2 business days. Requests will be approved based on business needs and team coverage.

      5. PTO Carryover
      Employees may carry over up to 5 unused PTO days to the next calendar year. Any PTO beyond 5 days that is not used by December 31 will be forfeited. Employees will receive a reminder in November about their remaining PTO balance.

      6. PTO Payout
      Upon voluntary separation, employees with at least 90 days of service will receive a payout for accrued but unused PTO, up to a maximum of 10 days. Involuntary termination for cause does not qualify for PTO payout.

      7. Holidays
      The company observes 10 paid holidays per year, which are separate from PTO. A full holiday schedule is published at the beginning of each year. If a holiday falls on a weekend, it will be observed on the nearest weekday.

      8. Blackout Periods
      Certain departments may designate blackout periods during critical business times when PTO cannot be taken. Blackout periods will be announced at least 30 days in advance.
    TEXT
  },
  {
    title: "Parental Leave Policy",
    content: <<~TEXT
      Parental Leave Policy

      Effective Date: January 1, 2025

      1. Overview
      We are committed to supporting employees during significant life events. Our parental leave policy provides paid time off for the birth, adoption, or foster placement of a child. This policy applies equally to all parents regardless of gender.

      2. Eligibility
      All full-time employees who have completed at least 6 months of continuous employment are eligible for parental leave. Employees must notify HR at least 30 days before the expected start of leave when possible.

      3. Leave Duration
      - Birth parents: 16 weeks of fully paid leave
      - Non-birth parents (including adoptive and foster parents): 8 weeks of fully paid leave
      - Additional unpaid leave: Up to 4 weeks of additional unpaid leave may be requested

      Leave may be taken consecutively or, with manager approval, intermittently within the first 12 months following the birth, adoption, or placement.

      4. Benefits During Leave
      All health insurance and other benefits continue during paid parental leave. The company will continue to pay its portion of insurance premiums. Employees on leave continue to accrue PTO and seniority.

      5. Return to Work
      Employees returning from parental leave are guaranteed the same or an equivalent position with the same pay, benefits, and seniority level. We encourage employees to discuss any needed accommodations (such as flexible schedules or gradual return) with their manager and HR.

      6. Flexible Return Options
      For the first 4 weeks after returning to work, parents may request a reduced schedule of no less than 60% of their normal hours at full pay. This must be arranged with the employee's manager and HR.

      7. Multiple Births or Adoptions
      In the case of multiple births (twins, triplets, etc.) or simultaneous adoption of multiple children, an additional 4 weeks of paid leave is provided.

      8. Partner Leave for Pregnancy Complications
      If a birth parent experiences pregnancy complications requiring bed rest or hospitalization, the non-birth parent may request up to 2 additional weeks of paid leave to provide support.

      9. Stillbirth and Pregnancy Loss
      Employees who experience a stillbirth (after 20 weeks of pregnancy) are entitled to the full birth parent leave. For pregnancy loss before 20 weeks, employees may take up to 2 weeks of paid bereavement leave, with additional unpaid leave available upon request.
    TEXT
  },
  {
    title: "Remote Work Policy",
    content: <<~TEXT
      Remote Work Policy

      Effective Date: January 1, 2025

      1. Overview
      We support flexible work arrangements that allow employees to work remotely while maintaining productivity and collaboration. This policy outlines the guidelines and expectations for remote work.

      2. Eligibility
      All full-time employees who have completed their 90-day onboarding period are eligible to work remotely. Certain roles that require physical presence (lab work, facilities management, etc.) may have limited remote work options as determined by the department head.

      3. Remote Work Options
      - Fully Remote: Employees may work from home full-time with manager approval. Fully remote employees are expected to visit the office at least once per quarter for team events and planning sessions.
      - Hybrid: Employees work from the office 2-3 days per week and remotely the remaining days. The specific in-office days are determined by the team and manager.
      - Occasional Remote: Employees primarily work in-office but may work remotely up to 4 days per month.

      4. Equipment and Workspace
      The company provides a one-time $1,000 home office stipend for newly approved remote employees to set up their workspace. This can be used for a desk, chair, monitor, keyboard, or other ergonomic equipment. Remote employees are also provided with a company laptop and any necessary software licenses.

      5. Internet and Connectivity
      Remote employees must have reliable high-speed internet (minimum 50 Mbps download speed). The company provides a monthly $75 internet stipend for fully remote employees.

      6. Working Hours and Availability
      Remote employees are expected to be available during core business hours (10 AM to 3 PM in their local time zone). Outside of core hours, employees may set their own schedules as long as they complete their required hours (typically 40 hours per week).

      Employees must respond to messages within 1 hour during core hours. Camera-on is expected for all video meetings unless bandwidth issues arise.

      7. Communication
      Remote employees must keep their calendar up to date and be reachable via Slack and email during working hours. All meetings should be scheduled with at least 24 hours notice when possible. Remote employees should proactively communicate their work status and progress.

      8. Security
      Remote employees must use the company VPN when accessing company systems. Work must only be performed on company-issued or approved devices. Employees must not work from public Wi-Fi networks without VPN protection. All company data must be stored on approved cloud platforms, not on local devices.

      9. International Remote Work
      Employees wishing to work from outside their home country must obtain approval from HR at least 30 days in advance. International remote work is limited to 30 calendar days per year due to tax and legal implications. Certain countries may be restricted due to regulatory requirements.

      10. Performance Expectations
      Remote employees are held to the same performance standards as in-office employees. Regular check-ins with managers (at least weekly) are required. If performance concerns arise, a remote employee may be asked to return to in-office work temporarily or permanently.
    TEXT
  }
]

policies.each do |policy_attrs|
  doc = PolicyDocument.find_or_initialize_by(title: policy_attrs[:title])
  if doc.new_record?
    doc.content = policy_attrs[:content]
    doc.save!
    puts "  Created: #{doc.title}"
  else
    puts "  Skipped (exists): #{doc.title}"
  end
end

puts "Done! #{PolicyDocument.count} documents in database."
