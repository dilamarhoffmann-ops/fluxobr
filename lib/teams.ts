export const parseTeams = (role?: string | string[] | null): string[] => {
  if (!role) return [];

  const collected: string[] = [];

  const extract = (value: unknown): void => {
    if (!value) return;

    if (Array.isArray(value)) {
      value.forEach(extract);
      return;
    }

    if (typeof value !== 'string') return;

    const trimmed = value.trim();
    if (!trimmed) return;

    if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
      try {
        extract(JSON.parse(trimmed));
        return;
      } catch {
        // Fallback to comma-separated parsing
      }
    }

    trimmed
      .split(',')
      .map(part => part.trim())
      .filter(Boolean)
      .forEach(part => collected.push(part));
  };

  extract(role);

  const seen = new Set<string>();
  return collected.filter(team => {
    const key = team.toLowerCase();
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
};

export const formatTeams = (teams: string[]): string => {
  return parseTeams(teams).join(', ');
};

export const belongsToTeam = (role?: string | string[] | null, teamName?: string | null): boolean => {
  if (!teamName) return false;
  const target = teamName.trim().toLowerCase();
  if (!target) return false;
  return parseTeams(role).some(team => team.toLowerCase() === target);
};

export const hasSharedTeam = (
  roleA?: string | string[] | null,
  roleB?: string | string[] | null
): boolean => {
  const teamsA = parseTeams(roleA).map(t => t.toLowerCase());
  if (teamsA.length === 0) return false;
  const setA = new Set(teamsA);
  return parseTeams(roleB).some(t => setA.has(t.toLowerCase()));
};
