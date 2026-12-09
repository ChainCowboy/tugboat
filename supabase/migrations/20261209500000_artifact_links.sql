-- Artifacts made on claude.ai (in the Claude app) arrive as a title and a link, with no file contents:
-- the helper spots the artifact card in Claude's reply. Files Claude Code writes keep arriving with contents.
alter table public.artifacts
  add column if not exists link text
  check (link is null or link ~ '^https://(claude\.ai|claude\.site)/');
