# How to read an issue. Shared by claim-next-issue.sh and wip.jq.

def label_names: [.labels[].name];
def has_label($name): label_names | index($name) != null;

# The issues named in "Depends on: #N" lines.
def dependencies: [(.body // "") | split("\n")[] | select(test("^\\s*depends on:"; "i"))
  | scan("#[0-9]+") | ltrimstr("#") | tonumber];
