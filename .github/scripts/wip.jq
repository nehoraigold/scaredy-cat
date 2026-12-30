# The WIP rules ("Limits" in docs/WORKFLOW.md). The input is {issues, prs}, with every open issue and PR.

include "issues";

def planning_stages: ["needs-design", "needs-tech-plan", "needs-test-plan"];
def stage_labels: planning_stages + ["needs-triage", "ready-for-dev", "needs-platform"];
def parked_stages: [label_names[] | select(startswith("parked:")) | ltrimstr("parked:")];
def in_a_stage: label_names - stage_labels != label_names;
def is_platform: has_label("platform") or has_label("needs-platform");
def never_parked: is_platform or has_label("P0") or has_label("P1");

def open_numbers: [.issues[].number, .prs[].number];
def is_actionable($open):
  (has_label("needs-human") or has_label("blocked") or (dependencies | any(.[]; IN($open[])))) | not;

# The developer removes ready-for-dev when its PR opens, and keeps in-progress until the merge.
def is_developer_work:
  has_label("ready-for-dev") or (has_label("in-progress") and (in_a_stage | not) and parked_stages == []);

# An issue with an open PR counts as that PR, which counts only if an agent opened it.
def usage:
  open_numbers as $open
  | [.prs[].closingIssuesReferences[].number] as $in_a_pr
  | [.issues[] | select((is_platform | not) and is_actionable($open))] as $counted
  | [$counted[] | select(is_developer_work and (.number | IN($in_a_pr[]) | not))] as $development
  | {
      developer: (($development | length) + ([.prs[] | select(.author.login == "app/claude")] | length)),
      waiting: ([$development[] | select(has_label("in-progress") | not)] | length)
    }
    + (reduce planning_stages[] as $stage ({}; .[$stage] = ([$counted[] | select(has_label($stage))] | length)));

def usage_line($limits):
  usage as $usage
  | "WIP: developer \($usage.developer)/\($limits.developer) (\($usage.waiting) waiting), "
    + (planning_stages | map("\(.) \($usage[.])/\($limits.planning)") | join(", "));

def priority:
  label_names as $names | (["P0", "P1", "P2", "P3"] | map(. as $p | $names | index($p) != null) | index(true)) // 4;

# $event is the number of the issue just parked, or null in a sweep.
def candidates($event):
  open_numbers as $open
  | [.issues[]
      | select((in_a_stage | not) and (parked_stages | length == 1))
      | select(if $event != null then .number == $event
               else is_actionable($open) and (has_label("in-progress") | not) end)]
  | sort_by(priority, .number);

def has_room($stage; $limits):
  .developer < $limits.developer and ($stage == "ready-for-dev" or .[$stage] < $limits.planning);

def admissions($limits; $event):
  usage as $usage
  | ($event != null or $usage.waiting < $limits.ready_minimum) as $is_open
  | reduce candidates($event)[] as $issue ({usage: $usage, admitted: []};
      ($issue | parked_stages[0]) as $stage
      | if ($issue | never_parked) or ($is_open and (.usage | has_room($stage; $limits))) then
          .admitted += [{number: $issue.number, stage: $stage}]
          | .usage[if $stage == "ready-for-dev" then "developer" else $stage end] +=
              (if ($issue | is_platform) then 0 else 1 end)
        else . end)
  | .admitted;
