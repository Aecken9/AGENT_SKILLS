#!/usr/bin/env node
// Shell-command guard for Claude Code (PreToolUse) and Gemini CLI (BeforeTool).
//
//   node guard.js --host claude|gemini     reads the hook event JSON on stdin
//   node guard.js --check "<command>"      prints the tier, for testing
//
// Tiers:
//   block  catastrophic, never runs
//   ask    push, deploy, destructive git, data deletion: needs the user's yes
//   allow  everything else
//
// Claude shows its own approval prompt for "ask". Gemini hooks can only allow or
// deny, so on Gemini an "ask" command is denied with a reason telling the agent to
// get the user's yes and rerun it with AGENT_GUARD_OK=1 in front.

const BLOCK = [
  [/\brm\s+(-[a-zA-Z]*[rf][a-zA-Z]*\s+)+(\/|~|\$HOME|\/\*|~\/\*)(\s|$)/, 'deletes the root or home directory'],
  [/\bmkfs(\.\w+)?\b/, 'formats a disk'],
  [/\bdd\b[^|;&]*\bof=\/dev\/(sd|nvme|disk|hd)/, 'overwrites a disk device'],
  [/:\(\)\s*\{\s*:\|:&\s*\};:/, 'fork bomb'],
  [/\bchmod\s+-R\s+0?777\s+\/(\s|$)/, 'opens permissions on the whole filesystem'],
  [/\bgit\s+push\b[^;&|]*(--force\b|-f\b|--force-with-lease\b)[^;&|]*\b(main|master)\b/, 'force-pushes the main branch'],
];

const ASK = [
  [/\bgit\s+push\b/, 'pushes to a remote'],
  [/\bgit\s+reset\s+--hard\b/, 'discards uncommitted work'],
  [/\bgit\s+clean\s+-[a-zA-Z]*f/, 'deletes untracked files'],
  [/\bgit\s+branch\s+(-D|--delete\s+--force)\b/, 'force-deletes a branch'],
  [/\bgit\s+(checkout|restore)\s+(--\s+)?\.(\s|$)/, 'discards all working-tree changes'],
  [/\bgit\s+(rebase|filter-branch|filter-repo)\b/, 'rewrites history'],
  [/\brm\s+(-[a-zA-Z]*r[a-zA-Z]*|--recursive)\b/, 'deletes recursively'],
  [/\b(DROP|TRUNCATE)\s+(TABLE|DATABASE|SCHEMA|INDEX)\b/i, 'drops database objects'],
  [/\bDELETE\s+FROM\s+\w+\s*(;|$|")/i, 'deletes every row in a table'],
  [/\b(prisma\s+migrate\s+(reset|deploy)|drizzle-kit\s+(push|migrate)|alembic\s+(upgrade|downgrade))\b/, 'runs a database migration'],
  [/\bdocker\s+(system\s+prune|volume\s+(rm|prune))\b/, 'deletes Docker data'],
  [/\bkubectl\s+delete\b/, 'deletes Kubernetes resources'],
  [/\bterraform\s+(apply|destroy)\b/, 'changes infrastructure'],
  [/\b(vercel\s+(deploy|--prod)|netlify\s+deploy|fly\s+deploy|railway\s+up|coolify\s+deploy|wrangler\s+(deploy|publish))\b/, 'deploys'],
  [/\b(npm|pnpm|yarn)\s+publish\b/, 'publishes a package'],
  [/\bgh\s+(pr\s+(create|merge)|release\s+create|repo\s+delete)\b/, 'changes GitHub state'],
  [/\b(curl|wget)\b[^|]*\|\s*(sudo\s+)?(ba|z)?sh\b/, 'pipes a download into a shell'],
];

// The AGENT_GUARD_OK=1 bypass is honored on Gemini only. Claude asks the user itself.
function classify(cmd, host = 'claude') {
  for (const [re, why] of BLOCK) if (re.test(cmd)) return { tier: 'block', why };
  if (host === 'gemini' && /^\s*AGENT_GUARD_OK=1\s/.test(cmd)) return { tier: 'allow', why: 'user approved' };
  for (const [re, why] of ASK) if (re.test(cmd)) return { tier: 'ask', why };
  return { tier: 'allow', why: '' };
}

const args = process.argv.slice(2);
if (args[0] === '--check') {
  const r = classify(args.slice(1).join(' '), process.env.GUARD_HOST);
  console.log(r.tier + (r.why ? `: ${r.why}` : ''));
  process.exit(0);
}
const host = args.includes('--host') ? args[args.indexOf('--host') + 1] : 'claude';

let raw = '';
process.stdin.on('data', (d) => (raw += d));
process.stdin.on('end', () => {
  let cmd = '';
  try {
    const ev = JSON.parse(raw);
    cmd = (ev.tool_input && ev.tool_input.command) || '';
  } catch {
    process.exit(0); // never break the agent on bad input
  }
  const { tier, why } = classify(cmd, host);
  if (tier === 'allow') process.exit(0);

  if (host === 'gemini') {
    const reason = tier === 'block'
      ? `Blocked by AGENT_SKILLS guard: this command ${why}. Do not retry it.`
      : `AGENT_SKILLS guard: this command ${why}. Ask the user first. If they say yes, rerun it with AGENT_GUARD_OK=1 in front.`;
    process.stdout.write(JSON.stringify({ decision: 'deny', reason }));
    process.exit(0);
  }
  process.stdout.write(JSON.stringify({
    hookSpecificOutput: {
      hookEventName: 'PreToolUse',
      permissionDecision: tier === 'block' ? 'deny' : 'ask',
      permissionDecisionReason: `AGENT_SKILLS guard: this command ${why}.`,
    },
  }));
  process.exit(0);
});
