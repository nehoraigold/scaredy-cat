/// The agents that review PRs, each with the label it approves with.
enum Reviewer {
  qa('qa-engineer', 'qa-approved'),
  architect('architect', 'arch-approved'),
  designer('designer', 'design-approved');

  const Reviewer(this.role, this.approvalLabel);

  final String role;
  final String approvalLabel;
}
