/// Every link target in [markdown], in order.
Iterable<String> linkTargets(String markdown) =>
    RegExp(r'\]\(([^)]+)\)')
        .allMatches(markdown)
        .map((match) => match.group(1)!);
