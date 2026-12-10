-- Tugboat demo crew: pretend builders, Harbors, Voyages and launched Vessels so the app looks lived-in.
-- Safe to run more than once: it clears the demo crew first. Remove it all with demo_crew_remove.sql.
-- Every account here uses @tugboat-demo.invalid (a domain that cannot receive mail), so no one can sign in as them.
begin;
delete from auth.users where email like '%@tugboat-demo.invalid';
do $demo$
declare dom text;
begin
  select allowed_email_domain into dom from public.app_config where id = 1;
  update public.app_config set allowed_email_domain = null where id = 1;
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'mara@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Mara Lindqvist", "demo": true}', '2026-10-31T21:00:00+00:00', '2026-10-31T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'mara', bio = 'Design engineer. Ships small tools that make teams faster.', avatar_url = '/art/faces/mara.svg', created_at = '2026-10-31T21:00:00+00:00' where id = '6e065d92-1d69-5a70-b3e1-ce3e92a157e8';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('d1d38134-2e75-5fb1-92d9-f60ce4461472', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'dev@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Devon Okafor", "demo": true}', '2026-11-02T21:00:00+00:00', '2026-11-02T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'dev', bio = 'Backend by day, toy apps by night. Ask me about queues.', avatar_url = '/art/faces/dev.svg', created_at = '2026-11-02T21:00:00+00:00' where id = 'd1d38134-2e75-5fb1-92d9-f60ce4461472';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('5f00da3e-80f4-50d5-91ae-e14defa871bd', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'priya@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Priya Raman", "demo": true}', '2026-11-04T21:00:00+00:00', '2026-11-04T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'priya', bio = 'Product lead. I prompt in bullet points.', avatar_url = '/art/faces/priya.svg', created_at = '2026-11-04T21:00:00+00:00' where id = '5f00da3e-80f4-50d5-91ae-e14defa871bd';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('5dfe4086-4020-5394-bfbd-bdc0f139cb90', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'theo@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Theo Marchetti", "demo": true}', '2026-11-06T21:00:00+00:00', '2026-11-06T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'theo', bio = 'Data viz + maps. If it has coordinates, I want it.', avatar_url = '/art/faces/theo.svg', created_at = '2026-11-06T21:00:00+00:00' where id = '5dfe4086-4020-5394-bfbd-bdc0f139cb90';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('1372a18c-277f-5074-adb9-b86269fd65dd', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'june@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "June Park", "demo": true}', '2026-11-08T21:00:00+00:00', '2026-11-08T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'june', bio = 'Front-end craftsperson. Pixel-perfect or bust.', avatar_url = '/art/faces/june.svg', created_at = '2026-11-08T21:00:00+00:00' where id = '1372a18c-277f-5074-adb9-b86269fd65dd';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('95dd3648-e523-58a1-8d36-4caa8c66069a', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'sam@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Sam Whitfield", "demo": true}', '2026-11-10T21:00:00+00:00', '2026-11-10T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'sam', bio = 'Ops nerd. Automating my own job, one script at a time.', avatar_url = '/art/faces/sam.svg', created_at = '2026-11-10T21:00:00+00:00' where id = '95dd3648-e523-58a1-8d36-4caa8c66069a';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('a1c47eb7-2aff-5358-9113-353a2ba2db2d', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'ines@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "In\u00e9s Carvalho", "demo": true}', '2026-11-12T21:00:00+00:00', '2026-11-12T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'ines', bio = 'Writer turned builder. Docs are a product.', avatar_url = '/art/faces/ines.svg', created_at = '2026-11-12T21:00:00+00:00' where id = 'a1c47eb7-2aff-5358-9113-353a2ba2db2d';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('9b367d50-52c5-5e18-8215-df84c2d63a43', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'kofi@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Kofi Mensah", "demo": true}', '2026-11-14T21:00:00+00:00', '2026-11-14T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'kofi', bio = 'Game jams, physics toys, anything with a frame loop.', avatar_url = '/art/faces/kofi.svg', created_at = '2026-11-14T21:00:00+00:00' where id = '9b367d50-52c5-5e18-8215-df84c2d63a43';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('59a5109e-5c07-533c-8a4e-00d58ebcfca8', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'lena@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Lena Hoffmann", "demo": true}', '2026-11-16T21:00:00+00:00', '2026-11-16T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'lena', bio = 'Analyst. Spreadsheets became web apps and I never went back.', avatar_url = '/art/faces/lena.svg', created_at = '2026-11-16T21:00:00+00:00' where id = '59a5109e-5c07-533c-8a4e-00d58ebcfca8';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('9ae68257-0826-5d18-8ef5-bcecb81121ab', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'rafa@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Rafael Duarte", "demo": true}', '2026-11-18T21:00:00+00:00', '2026-11-18T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'rafa', bio = 'Founder. Building the plane while Claude flies it.', avatar_url = '/art/faces/rafa.svg', created_at = '2026-11-18T21:00:00+00:00' where id = '9ae68257-0826-5d18-8ef5-bcecb81121ab';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'aiko@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Aiko Tanaka", "demo": true}', '2026-11-20T21:00:00+00:00', '2026-11-20T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'aiko', bio = 'Accessibility first. Keyboard shortcuts for everything.', avatar_url = '/art/faces/aiko.svg', created_at = '2026-11-20T21:00:00+00:00' where id = '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8';
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ('4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'cole@tugboat-demo.invalid', '', '{"provider":"demo"}', '{"full_name": "Cole Brennan", "demo": true}', '2026-11-22T21:00:00+00:00', '2026-11-22T21:00:00+00:00', '', '', '', '');
  update public.profiles set handle = 'cole', bio = 'Sales engineer who learned to love the terminal.', avatar_url = '/art/faces/cole.svg', created_at = '2026-11-22T21:00:00+00:00' where id = '4ffec3d6-07e9-5312-9c5f-65e9c723cd37';
  update public.app_config set allowed_email_domain = dom where id = 1;
end $demo$;
insert into public.swarms (id, slug, name, description, created_by, created_at) values ('924f1e09-6919-5a3d-b669-c5075e0d4d4f', 'demo-night-shift-labs', 'Night Shift Labs', 'Builders who do their best work after dark.', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-11-05T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('924f1e09-6919-5a3d-b669-c5075e0d4d4f', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', 'owner', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('924f1e09-6919-5a3d-b669-c5075e0d4d4f', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', 'member', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('924f1e09-6919-5a3d-b669-c5075e0d4d4f', '9b367d50-52c5-5e18-8215-df84c2d63a43', 'member', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('924f1e09-6919-5a3d-b669-c5075e0d4d4f', '1372a18c-277f-5074-adb9-b86269fd65dd', 'member', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('924f1e09-6919-5a3d-b669-c5075e0d4d4f', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', 'member', '2026-11-06T21:00:00+00:00');
insert into public.swarms (id, slug, name, description, created_by, created_at) values ('ac72ca5d-f6b4-5012-ab84-c5eceb448dfd', 'demo-pine-street', 'Pine Street Studio', 'A design-and-data studio that ships every Friday.', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-05T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('ac72ca5d-f6b4-5012-ab84-c5eceb448dfd', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', 'owner', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('ac72ca5d-f6b4-5012-ab84-c5eceb448dfd', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', 'member', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('ac72ca5d-f6b4-5012-ab84-c5eceb448dfd', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', 'member', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('ac72ca5d-f6b4-5012-ab84-c5eceb448dfd', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'member', '2026-11-06T21:00:00+00:00');
insert into public.swarms (id, slug, name, description, created_by, created_at) values ('50404c5c-c4e9-5902-8b06-0c61a43b519c', 'demo-gulf-coast-guild', 'Gulf Coast Guild', 'Ops, sales and founders automating the boring parts.', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-05T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('50404c5c-c4e9-5902-8b06-0c61a43b519c', '9ae68257-0826-5d18-8ef5-bcecb81121ab', 'owner', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('50404c5c-c4e9-5902-8b06-0c61a43b519c', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'member', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('50404c5c-c4e9-5902-8b06-0c61a43b519c', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', 'member', '2026-11-06T21:00:00+00:00');
insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ('50404c5c-c4e9-5902-8b06-0c61a43b519c', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'member', '2026-11-06T21:00:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('1fee520a-0f39-5aa2-8d84-4b12e8f4c940', 'Team rituals toolkit', 'Little tools for stand-ups and focus time.', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', 'public', '924f1e09-6919-5a3d-b669-c5075e0d4d4f', 'done', '2026-11-23T18:00:00+00:00', '2026-11-23T21:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('1fee520a-0f39-5aa2-8d84-4b12e8f4c940', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', 'owner', '2026-11-23T18:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('1fee520a-0f39-5aa2-8d84-4b12e8f4c940', '1372a18c-277f-5074-adb9-b86269fd65dd', 'crew', '2026-11-23T18:05:00+00:00', true);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('134b2926-de14-5d0d-8195-6e25755da031', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', 'Team rituals toolkit', 'public', false, '2026-11-23T18:00:00+00:00', '2026-11-23T18:40:00+00:00', '2026-11-23T18:40:00+00:00', 'claude-opus-5-5', 68, 'keystrokes', 4, '1fee520a-0f39-5aa2-8d84-4b12e8f4c940');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('801d87a6-a488-5e8a-a5de-9e3898d6679f', '134b2926-de14-5d0d-8195-6e25755da031', 1, 'Make a pomodoro timer with a ring that fills as time passes', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-23T18:02:00+00:00', '2026-11-23T18:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('de04cee0-e303-53bc-8c3d-002e1033904a', '134b2926-de14-5d0d-8195-6e25755da031', 2, 'Add short and long break modes as buttons', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-23T18:11:00+00:00', '2026-11-23T18:12:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('6c764443-1ec2-541c-9079-bef51a3ad672', '134b2926-de14-5d0d-8195-6e25755da031', 3, 'Space bar should start and pause', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-11-23T18:20:00+00:00', '2026-11-23T18:21:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('167f666a-8136-5b51-b2f5-cfc853420312', '134b2926-de14-5d0d-8195-6e25755da031', 4, 'Show the time left in the tab title', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-11-23T18:29:00+00:00', '2026-11-23T18:30:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('d6f07ddc-5ac4-50ee-a89e-4ced73c90603', '1372a18c-277f-5074-adb9-b86269fd65dd', 'Team rituals toolkit', 'public', false, '2026-11-23T18:46:00+00:00', '2026-11-23T19:08:00+00:00', '2026-11-23T19:08:00+00:00', 'claude-opus-5-5', 51, 'keystrokes', 2, '1fee520a-0f39-5aa2-8d84-4b12e8f4c940');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('f5bf2695-a599-52d3-9976-b4e9fb5d8d97', 'd6f07ddc-5ac4-50ee-a89e-4ced73c90603', 1, 'Now a tiny page that shows a quote for stand-up, click for the next one', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-23T18:48:00+00:00', '2026-11-23T18:49:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('e0c15009-3d57-557c-aa6a-af309402ec46', 'd6f07ddc-5ac4-50ee-a89e-4ced73c90603', 2, 'Make the quote font serif and bigger', 'Added. It updates as you type.', 'claude-opus-5-5', 'done', '2026-11-23T18:57:00+00:00', '2026-11-23T18:58:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('823d74f9-c495-5621-b9a0-2542061399a6', 'd6f07ddc-5ac4-50ee-a89e-4ced73c90603', 'focus-timer.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Focus Timer</title>
<style>
  :root { --accent: #e0533f; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .center { text-align: center; }
  .modes { display: flex; gap: 8px; justify-content: center; margin-bottom: 22px; }
  .modes .on { background: var(--accent); color: #fff; }
  .ring { width: 220px; height: 220px; border-radius: 50%; margin: 0 auto 22px; display: grid; place-items: center; }
  .inner { width: 184px; height: 184px; border-radius: 50%; background: #fff; display: grid; place-items: center; }
  #time { font: 800 48px ui-monospace, monospace; }
</style>
</head>
<body>
<main>
<h1>Focus Timer</h1>
<p class="sub">Twenty-five on, five off. Space to start and pause.</p>
<div class="card center">
  <div class="modes">
    <button class="ghost on" data-mode="Focus">Focus</button>
    <button class="ghost" data-mode="Short">Short break</button>
    <button class="ghost" data-mode="Long">Long break</button>
  </div>
  <div id="ring" class="ring"><div class="inner"><span id="time">25:00</span></div></div>
  <button id="go">Start</button>
</div>
</main>
<script>
const el = document.getElementById(''time''), ring = document.getElementById(''ring'');
let left = 25 * 60, total = left, timer = null, mode = ''Focus'';
const modes = { Focus: 25, Short: 5, Long: 15 };
function fmt(s) { return String(Math.floor(s / 60)).padStart(2, ''0'') + '':'' + String(s % 60).padStart(2, ''0''); }
function draw() {
  el.textContent = fmt(left);
  ring.style.background = `conic-gradient(var(--accent) ${360 * (1 - left / total)}deg, #e6ebef 0)`;
  document.title = fmt(left) + '' · '' + mode;
}
function tick() {
  if (left <= 0) { clearInterval(timer); timer = null; document.getElementById(''go'').textContent = ''Start''; return; }
  left--; draw();
}
document.getElementById(''go'').onclick = (e) => {
  if (timer) { clearInterval(timer); timer = null; e.target.textContent = ''Start''; }
  else { timer = setInterval(tick, 1000); e.target.textContent = ''Pause''; }
};
document.querySelectorAll(''[data-mode]'').forEach((b) => b.onclick = () => {
  mode = b.dataset.mode; left = total = modes[mode] * 60;
  document.querySelectorAll(''[data-mode]'').forEach((x) => x.classList.toggle(''on'', x === b));
  draw();
});
document.addEventListener(''keydown'', (e) => { if (e.code === ''Space'') { e.preventDefault(); document.getElementById(''go'').click(); } });
draw();
</script>
</body>
</html>
', 3396, 2, 1, '2026-11-23T18:49:00+00:00', '2026-11-23T18:49:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('f572ec92-b42b-5ec2-9208-783e843a6b47', '1372a18c-277f-5074-adb9-b86269fd65dd', 'd6f07ddc-5ac4-50ee-a89e-4ced73c90603', 'Focus Timer', 'file', 'focus-timer.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Focus Timer</title>
<style>
  :root { --accent: #e0533f; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .center { text-align: center; }
  .modes { display: flex; gap: 8px; justify-content: center; margin-bottom: 22px; }
  .modes .on { background: var(--accent); color: #fff; }
  .ring { width: 220px; height: 220px; border-radius: 50%; margin: 0 auto 22px; display: grid; place-items: center; }
  .inner { width: 184px; height: 184px; border-radius: 50%; background: #fff; display: grid; place-items: center; }
  #time { font: 800 48px ui-monospace, monospace; }
</style>
</head>
<body>
<main>
<h1>Focus Timer</h1>
<p class="sub">Twenty-five on, five off. Space to start and pause.</p>
<div class="card center">
  <div class="modes">
    <button class="ghost on" data-mode="Focus">Focus</button>
    <button class="ghost" data-mode="Short">Short break</button>
    <button class="ghost" data-mode="Long">Long break</button>
  </div>
  <div id="ring" class="ring"><div class="inner"><span id="time">25:00</span></div></div>
  <button id="go">Start</button>
</div>
</main>
<script>
const el = document.getElementById(''time''), ring = document.getElementById(''ring'');
let left = 25 * 60, total = left, timer = null, mode = ''Focus'';
const modes = { Focus: 25, Short: 5, Long: 15 };
function fmt(s) { return String(Math.floor(s / 60)).padStart(2, ''0'') + '':'' + String(s % 60).padStart(2, ''0''); }
function draw() {
  el.textContent = fmt(left);
  ring.style.background = `conic-gradient(var(--accent) ${360 * (1 - left / total)}deg, #e6ebef 0)`;
  document.title = fmt(left) + '' · '' + mode;
}
function tick() {
  if (left <= 0) { clearInterval(timer); timer = null; document.getElementById(''go'').textContent = ''Start''; return; }
  left--; draw();
}
document.getElementById(''go'').onclick = (e) => {
  if (timer) { clearInterval(timer); timer = null; e.target.textContent = ''Start''; }
  else { timer = setInterval(tick, 1000); e.target.textContent = ''Pause''; }
};
document.querySelectorAll(''[data-mode]'').forEach((b) => b.onclick = () => {
  mode = b.dataset.mode; left = total = modes[mode] * 60;
  document.querySelectorAll(''[data-mode]'').forEach((x) => x.classList.toggle(''on'', x === b));
  draw();
});
document.addEventListener(''keydown'', (e) => { if (e.code === ''Space'') { e.preventDefault(); document.getElementById(''go'').click(); } });
draw();
</script>
</body>
</html>
', 'public', '2026-11-23T18:51:00+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('c4284c88-0479-5ca3-b206-c3597d765c49', 'd6f07ddc-5ac4-50ee-a89e-4ced73c90603', 'quotes.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Morning Quotes</title>
<style>
  :root { --accent: #b45309; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  figure { margin: 0; cursor: pointer; } blockquote { font: italic 600 26px Georgia, serif; margin: 0 0 12px; } figcaption { color: var(--mute); }
</style>
</head>
<body>
<main>
<h1>Morning Quotes</h1><p class="sub">One for the stand-up. Click for another.</p><figure class="card" id="q"></figure>
</main>
<script>
const Q=[["Ship early, ship often.", "Team motto"], ["Make it work, make it right, make it fast.", "Old engineering advice"], ["Done is better than perfect.", "Office poster"], ["The best way to predict the future is to build it.", "Common saying"], ["Small boats move big ships.", "Harbor wisdom"]];let i=0;const f=document.getElementById(''q'');function s(){const [t,a]=Q[i++%Q.length];f.innerHTML=`<blockquote>“${t}”</blockquote><figcaption>— ${a}</figcaption>`}f.onclick=s;s();
</script>
</body>
</html>
', 1960, 6, 2, '2026-11-23T18:58:00+00:00', '2026-11-23T18:58:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('8e9d9e01-ed41-53c3-8d1d-b87ed84a44c2', '1372a18c-277f-5074-adb9-b86269fd65dd', 'd6f07ddc-5ac4-50ee-a89e-4ced73c90603', 'Morning Quotes', 'file', 'quotes.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Morning Quotes</title>
<style>
  :root { --accent: #b45309; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  figure { margin: 0; cursor: pointer; } blockquote { font: italic 600 26px Georgia, serif; margin: 0 0 12px; } figcaption { color: var(--mute); }
</style>
</head>
<body>
<main>
<h1>Morning Quotes</h1><p class="sub">One for the stand-up. Click for another.</p><figure class="card" id="q"></figure>
</main>
<script>
const Q=[["Ship early, ship often.", "Team motto"], ["Make it work, make it right, make it fast.", "Old engineering advice"], ["Done is better than perfect.", "Office poster"], ["The best way to predict the future is to build it.", "Common saying"], ["Small boats move big ships.", "Harbor wisdom"]];let i=0;const f=document.getElementById(''q'');function s(){const [t,a]=Q[i++%Q.length];f.innerHTML=`<blockquote>“${t}”</blockquote><figcaption>— ${a}</figcaption>`}f.onclick=s;s();
</script>
</body>
</html>
', 'public', '2026-11-23T19:00:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('62300d79-b0c3-580b-9b6d-bcd78e61a3e5', '134b2926-de14-5d0d-8195-6e25755da031', '1fee520a-0f39-5aa2-8d84-4b12e8f4c940', '1372a18c-277f-5074-adb9-b86269fd65dd', 'Show the time left in the tab title', true, true, '2026-11-23T18:28:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('4501ebd4-f35f-50d2-8a02-77896caf4f1c', '62300d79-b0c3-580b-9b6d-bcd78e61a3e5', '1372a18c-277f-5074-adb9-b86269fd65dd', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '134b2926-de14-5d0d-8195-6e25755da031', '2026-11-23T18:29:00+00:00', true, '167f666a-8136-5b51-b2f5-cfc853420312', '2026-11-23T18:29:00+00:00');
insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ('1fee520a-0f39-5aa2-8d84-4b12e8f4c940', '6c764443-1ec2-541c-9079-bef51a3ad672', 'This reply missed the keyboard part', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-23T18:22:00+00:00');
insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ('1fee520a-0f39-5aa2-8d84-4b12e8f4c940', 'published', 'Little tools for stand-ups and focus time.', '2026-11-23T19:14:00+00:00', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-11-23T19:14:00+00:00', '2026-11-23T19:14:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('8c73b71e-f3eb-56bd-a4ed-0c3c9027b4d4', 'Queue worker hardening', 'Retries, backoff and a summary bot.', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', 'public', '924f1e09-6919-5a3d-b669-c5075e0d4d4f', 'open', '2026-11-26T21:00:00+00:00', '2026-11-27T00:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('8c73b71e-f3eb-56bd-a4ed-0c3c9027b4d4', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', 'owner', '2026-11-26T21:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('8c73b71e-f3eb-56bd-a4ed-0c3c9027b4d4', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'crew', '2026-11-26T21:05:00+00:00', true);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('a55e26de-6d82-524e-bc95-4dea05c7a737', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', 'Queue worker hardening', 'public', false, '2026-11-26T21:00:00+00:00', '2026-11-26T21:40:00+00:00', '2026-11-26T21:40:00+00:00', 'claude-opus-5-5', 57, 'keystrokes', 4, '8c73b71e-f3eb-56bd-a4ed-0c3c9027b4d4');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('fcbd398a-17f9-5067-b215-4b9a31bdd9e9', 'a55e26de-6d82-524e-bc95-4dea05c7a737', 1, 'Write a retry helper with exponential backoff and jitter in TypeScript', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-26T21:02:00+00:00', '2026-11-26T21:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('b075c685-bebf-55b1-9cfd-dabce5fc5a7d', 'a55e26de-6d82-524e-bc95-4dea05c7a737', 2, 'Only retry on 429 and 5xx', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-26T21:11:00+00:00', '2026-11-26T21:12:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('f308529b-8251-5647-9149-b5a5414b25dd', 'a55e26de-6d82-524e-bc95-4dea05c7a737', 3, 'Add an onRetry callback for logging', 'Added. It updates as you type.', 'claude-opus-5-5', 'done', '2026-11-26T21:20:00+00:00', '2026-11-26T21:21:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('597c279a-a489-52bb-9eaf-f672d4590f31', 'a55e26de-6d82-524e-bc95-4dea05c7a737', 4, 'Now a python script that summarizes yesterday’s signups from a CSV', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-26T21:29:00+00:00', '2026-11-26T21:30:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('ec844550-75e3-5b19-ab02-99142c60f2ae', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'Queue worker hardening', 'public', false, '2026-11-26T21:46:00+00:00', '2026-11-26T22:08:00+00:00', '2026-11-26T22:08:00+00:00', 'claude-opus-5-5', 52, 'keystrokes', 2, '8c73b71e-f3eb-56bd-a4ed-0c3c9027b4d4');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('aa54b4df-867a-5060-b4c0-f563eb304a4e', 'ec844550-75e3-5b19-ab02-99142c60f2ae', 1, 'Group by plan, biggest first', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-26T21:48:00+00:00', '2026-11-26T21:49:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('9664bd09-b8c7-5180-bfec-d95f824f5207', 'ec844550-75e3-5b19-ab02-99142c60f2ae', 2, 'Add a --post flag that sends it to our webhook', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-26T21:57:00+00:00', '2026-11-26T21:58:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('75797b47-6225-5575-9213-e3927ed68d29', 'ec844550-75e3-5b19-ab02-99142c60f2ae', 'src/retry.ts', 'typescript', '// Retry with exponential backoff and jitter. Used by every outbound call in the queue worker.
export type RetryOptions = { tries?: number; base?: number; max?: number; onRetry?: (err: unknown, attempt: number) => void };

export async function retry<T>(fn: () => Promise<T>, { tries = 5, base = 200, max = 8000, onRetry }: RetryOptions = {}): Promise<T> {
  let last: unknown;
  for (let attempt = 1; attempt <= tries; attempt++) {
    try {
      return await fn();
    } catch (err) {
      last = err;
      if (attempt === tries || !retryable(err)) break;
      onRetry?.(err, attempt);
      const wait = Math.min(max, base * 2 ** (attempt - 1));
      await sleep(wait / 2 + Math.random() * (wait / 2));
    }
  }
  throw last;
}

function retryable(err: unknown) {
  const status = (err as { status?: number })?.status;
  return status === undefined || status === 429 || status >= 500;
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
', 966, 6, 1, '2026-11-26T21:49:00+00:00', '2026-11-26T21:49:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('0ed0862e-f01b-58a7-8cb8-5813be6bd622', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'ec844550-75e3-5b19-ab02-99142c60f2ae', 'Retry with backoff', 'file', 'src/retry.ts', 'typescript', '// Retry with exponential backoff and jitter. Used by every outbound call in the queue worker.
export type RetryOptions = { tries?: number; base?: number; max?: number; onRetry?: (err: unknown, attempt: number) => void };

export async function retry<T>(fn: () => Promise<T>, { tries = 5, base = 200, max = 8000, onRetry }: RetryOptions = {}): Promise<T> {
  let last: unknown;
  for (let attempt = 1; attempt <= tries; attempt++) {
    try {
      return await fn();
    } catch (err) {
      last = err;
      if (attempt === tries || !retryable(err)) break;
      onRetry?.(err, attempt);
      const wait = Math.min(max, base * 2 ** (attempt - 1));
      await sleep(wait / 2 + Math.random() * (wait / 2));
    }
  }
  throw last;
}

function retryable(err: unknown) {
  const status = (err as { status?: number })?.status;
  return status === undefined || status === 429 || status >= 500;
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
', 'public', '2026-11-26T21:51:00+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('964ceb01-7aca-54be-a4cb-951e156baf3c', 'ec844550-75e3-5b19-ab02-99142c60f2ae', 'signups.py', 'python', '"""Pull yesterday''s signups from the CSV export and post a one-line summary to the team channel."""
import csv
import datetime as dt
import json
import sys
import urllib.request

WEBHOOK = "https://hooks.example.com/team"  # set yours here


def load(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def summarize(rows, day):
    today = [r for r in rows if r["created"].startswith(day.isoformat())]
    by_plan = {}
    for r in today:
        by_plan[r["plan"]] = by_plan.get(r["plan"], 0) + 1
    parts = ", ".join(f"{n} {p}" for p, n in sorted(by_plan.items(), key=lambda x: -x[1]))
    return f"{len(today)} signups on {day:%a %b %d}: {parts or ''none''}"


def post(text):
    req = urllib.request.Request(WEBHOOK, data=json.dumps({"text": text}).encode(), headers={"Content-Type": "application/json"})
    urllib.request.urlopen(req, timeout=10)


if __name__ == "__main__":
    day = dt.date.today() - dt.timedelta(days=1)
    msg = summarize(load(sys.argv[1]), day)
    print(msg)
    if "--post" in sys.argv:
        post(msg)
', 1072, 5, 2, '2026-11-26T21:58:00+00:00', '2026-11-26T21:58:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('29ffb107-b870-5812-a5dd-0cdcc209a0c9', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'ec844550-75e3-5b19-ab02-99142c60f2ae', 'Signup summary bot', 'file', 'signups.py', 'python', '"""Pull yesterday''s signups from the CSV export and post a one-line summary to the team channel."""
import csv
import datetime as dt
import json
import sys
import urllib.request

WEBHOOK = "https://hooks.example.com/team"  # set yours here


def load(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def summarize(rows, day):
    today = [r for r in rows if r["created"].startswith(day.isoformat())]
    by_plan = {}
    for r in today:
        by_plan[r["plan"]] = by_plan.get(r["plan"], 0) + 1
    parts = ", ".join(f"{n} {p}" for p, n in sorted(by_plan.items(), key=lambda x: -x[1]))
    return f"{len(today)} signups on {day:%a %b %d}: {parts or ''none''}"


def post(text):
    req = urllib.request.Request(WEBHOOK, data=json.dumps({"text": text}).encode(), headers={"Content-Type": "application/json"})
    urllib.request.urlopen(req, timeout=10)


if __name__ == "__main__":
    day = dt.date.today() - dt.timedelta(days=1)
    msg = summarize(load(sys.argv[1]), day)
    print(msg)
    if "--post" in sys.argv:
        post(msg)
', 'public', '2026-11-26T22:00:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('4fe603ea-eab1-5e30-9465-98d0b0ad4b3d', 'a55e26de-6d82-524e-bc95-4dea05c7a737', '8c73b71e-f3eb-56bd-a4ed-0c3c9027b4d4', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'Now a python script that summarizes yesterday’s signups from a CSV', true, true, '2026-11-26T21:28:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('3b2ee3b8-7afe-5af3-b762-4e1b00093f11', '4fe603ea-eab1-5e30-9465-98d0b0ad4b3d', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', 'a55e26de-6d82-524e-bc95-4dea05c7a737', '2026-11-26T21:29:00+00:00', true, '597c279a-a489-52bb-9eaf-f672d4590f31', '2026-11-26T21:29:00+00:00');
insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ('8c73b71e-f3eb-56bd-a4ed-0c3c9027b4d4', 'f308529b-8251-5647-9149-b5a5414b25dd', 'This reply missed the keyboard part', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-26T21:22:00+00:00');
insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ('8c73b71e-f3eb-56bd-a4ed-0c3c9027b4d4', 'published', 'Retries, backoff and a summary bot.', '2026-11-26T22:14:00+00:00', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-26T22:14:00+00:00', '2026-11-26T22:14:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('a1af065c-655a-5a05-9e13-2f0022ee8ca4', 'Sprint board', 'A kanban board the whole team can drag around.', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'public', 'ac72ca5d-f6b4-5012-ab84-c5eceb448dfd', 'open', '2026-12-08T18:00:00+00:00', '2026-12-08T21:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('a1af065c-655a-5a05-9e13-2f0022ee8ca4', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'owner', '2026-12-08T18:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('a1af065c-655a-5a05-9e13-2f0022ee8ca4', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', 'crew', '2026-12-08T18:05:00+00:00', true);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('a1af065c-655a-5a05-9e13-2f0022ee8ca4', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', 'crew', '2026-12-08T18:05:00+00:00', false);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('b2490b58-9174-5e68-ad05-80268c2b4ef1', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'Sprint board', 'public', false, '2026-12-08T18:00:00+00:00', '2026-12-08T18:31:00+00:00', '2026-12-08T18:31:00+00:00', 'claude-opus-5-5', 73, 'keystrokes', 3, 'a1af065c-655a-5a05-9e13-2f0022ee8ca4');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('146231ad-7aa4-52fb-9a8e-a9d90b0acd08', 'b2490b58-9174-5e68-ad05-80268c2b4ef1', 1, 'Build a four-column kanban board: Backlog, Doing, Review, Shipped', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-12-08T18:02:00+00:00', '2026-12-08T18:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('dfdd3f9e-978b-5a7c-b38f-b7a32b218fbb', 'b2490b58-9174-5e68-ad05-80268c2b4ef1', 2, 'Cards should drag between columns', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-12-08T18:11:00+00:00', '2026-12-08T18:12:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('ff5d717b-a583-5bc3-955f-9c52836f7373', 'b2490b58-9174-5e68-ad05-80268c2b4ef1', 3, 'Show a count next to each column name', 'Added. It updates as you type.', 'claude-opus-5-5', 'done', '2026-12-08T18:20:00+00:00', '2026-12-08T18:21:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('ac389aff-74b2-5fc0-81de-d6d54e62cadb', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', 'Sprint board', 'public', false, '2026-12-08T18:37:00+00:00', '2026-12-08T18:59:00+00:00', '2026-12-08T18:59:00+00:00', 'claude-opus-5-5', 85, 'keystrokes', 2, 'a1af065c-655a-5a05-9e13-2f0022ee8ca4');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('7fe8ac70-de9f-57df-ac7e-9b60e9a178b7', 'ac389aff-74b2-5fc0-81de-d6d54e62cadb', 1, 'Add a form to create a card at the top', 'Changed it; the rest is untouched.', 'claude-opus-5-5', 'done', '2026-12-08T18:39:00+00:00', '2026-12-08T18:40:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('4ef2b32e-bafb-547d-a7ed-9ae46fad4209', 'ac389aff-74b2-5fc0-81de-d6d54e62cadb', 2, 'Left border on each card in the accent colour', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-12-08T18:48:00+00:00', '2026-12-08T18:49:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('5de7241e-ac54-567a-9446-f7b271c4a829', 'ac389aff-74b2-5fc0-81de-d6d54e62cadb', 'board.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sprint Board</title>
<style>
  :root { --accent: #0891b2; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  main { max-width: 1040px; }
  .add { display: flex; gap: 10px; margin-bottom: 18px; }
  .board { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; }
  .col { background: #e9eef2; border-radius: 14px; padding: 12px; min-height: 280px; }
  .col h2 { font-size: 14px; text-transform: uppercase; letter-spacing: .06em; margin: 4px 4px 12px; color: var(--mute); }
  .col h2 small { background: #fff; border-radius: 99px; padding: 1px 8px; margin-left: 4px; }
  .kcard { background: #fff; border-radius: 10px; padding: 12px; margin-bottom: 10px; box-shadow: 0 1px 2px rgba(0,0,0,.08); cursor: grab; border-left: 4px solid var(--accent); }
</style>
</head>
<body>
<main>
<h1>Sprint Board</h1>
<p class="sub">Drag cards between columns. Add one below.</p>
<form id="add" class="add"><input name="t" placeholder="New card…"><button>Add</button></form>
<div id="board" class="board"></div>
</main>
<script>
const DATA = [{"t": "Onboarding email copy", "c": 0}, {"t": "Fix flaky login test", "c": 1}, {"t": "Pricing page hero", "c": 1}, {"t": "Queue retries", "c": 2}, {"t": "Dark mode", "c": 3}, {"t": "CSV export", "c": 0}, {"t": "Billing webhooks", "c": 2}, {"t": "Team invites", "c": 3}, {"t": "Rate limiter", "c": 0}];
const COLS = ["Backlog", "Doing", "Review", "Shipped"];
const board = document.getElementById(''board'');
let drag = null;
function render() {
  board.innerHTML = '''';
  COLS.forEach((name, ci) => {
    const col = document.createElement(''section'');
    col.className = ''col'';
    col.innerHTML = `<h2>${name} <small>${DATA.filter((d) => d.c === ci).length}</small></h2>`;
    col.ondragover = (e) => e.preventDefault();
    col.ondrop = () => { if (drag) { drag.c = ci; drag = null; render(); } };
    DATA.filter((d) => d.c === ci).forEach((d) => {
      const card = document.createElement(''article'');
      card.className = ''kcard''; card.draggable = true; card.textContent = d.t;
      card.ondragstart = () => { drag = d; };
      col.append(card);
    });
    board.append(col);
  });
}
document.getElementById(''add'').onsubmit = (e) => {
  e.preventDefault();
  const v = e.target.t.value.trim();
  if (v) { DATA.push({ t: v, c: 0 }); e.target.reset(); render(); }
};
render();
</script>
</body>
</html>
', 3370, 3, 2, '2026-12-08T18:49:00+00:00', '2026-12-08T18:49:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('c7c5d83c-ebfa-5d66-bb74-23bad399d8f3', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', 'ac389aff-74b2-5fc0-81de-d6d54e62cadb', 'Sprint Board', 'file', 'board.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sprint Board</title>
<style>
  :root { --accent: #0891b2; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  main { max-width: 1040px; }
  .add { display: flex; gap: 10px; margin-bottom: 18px; }
  .board { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; }
  .col { background: #e9eef2; border-radius: 14px; padding: 12px; min-height: 280px; }
  .col h2 { font-size: 14px; text-transform: uppercase; letter-spacing: .06em; margin: 4px 4px 12px; color: var(--mute); }
  .col h2 small { background: #fff; border-radius: 99px; padding: 1px 8px; margin-left: 4px; }
  .kcard { background: #fff; border-radius: 10px; padding: 12px; margin-bottom: 10px; box-shadow: 0 1px 2px rgba(0,0,0,.08); cursor: grab; border-left: 4px solid var(--accent); }
</style>
</head>
<body>
<main>
<h1>Sprint Board</h1>
<p class="sub">Drag cards between columns. Add one below.</p>
<form id="add" class="add"><input name="t" placeholder="New card…"><button>Add</button></form>
<div id="board" class="board"></div>
</main>
<script>
const DATA = [{"t": "Onboarding email copy", "c": 0}, {"t": "Fix flaky login test", "c": 1}, {"t": "Pricing page hero", "c": 1}, {"t": "Queue retries", "c": 2}, {"t": "Dark mode", "c": 3}, {"t": "CSV export", "c": 0}, {"t": "Billing webhooks", "c": 2}, {"t": "Team invites", "c": 3}, {"t": "Rate limiter", "c": 0}];
const COLS = ["Backlog", "Doing", "Review", "Shipped"];
const board = document.getElementById(''board'');
let drag = null;
function render() {
  board.innerHTML = '''';
  COLS.forEach((name, ci) => {
    const col = document.createElement(''section'');
    col.className = ''col'';
    col.innerHTML = `<h2>${name} <small>${DATA.filter((d) => d.c === ci).length}</small></h2>`;
    col.ondragover = (e) => e.preventDefault();
    col.ondrop = () => { if (drag) { drag.c = ci; drag = null; render(); } };
    DATA.filter((d) => d.c === ci).forEach((d) => {
      const card = document.createElement(''article'');
      card.className = ''kcard''; card.draggable = true; card.textContent = d.t;
      card.ondragstart = () => { drag = d; };
      col.append(card);
    });
    board.append(col);
  });
}
document.getElementById(''add'').onsubmit = (e) => {
  e.preventDefault();
  const v = e.target.t.value.trim();
  if (v) { DATA.push({ t: v, c: 0 }); e.target.reset(); render(); }
};
render();
</script>
</body>
</html>
', 'public', '2026-12-08T18:51:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('c161d259-b4a7-5963-b4a2-9347ff6bee59', 'b2490b58-9174-5e68-ad05-80268c2b4ef1', 'a1af065c-655a-5a05-9e13-2f0022ee8ca4', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', 'Show a count next to each column name', true, true, '2026-12-08T18:19:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('0599365a-1df6-558b-b1ce-c1b50afd2eb2', 'c161d259-b4a7-5963-b4a2-9347ff6bee59', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'b2490b58-9174-5e68-ad05-80268c2b4ef1', '2026-12-08T18:20:00+00:00', true, 'ff5d717b-a583-5bc3-955f-9c52836f7373', '2026-12-08T18:20:00+00:00');
insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ('a1af065c-655a-5a05-9e13-2f0022ee8ca4', 'ff5d717b-a583-5bc3-955f-9c52836f7373', 'This reply missed the keyboard part', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-12-08T18:22:00+00:00');
insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ('a1af065c-655a-5a05-9e13-2f0022ee8ca4', 'published', 'A kanban board the whole team can drag around.', '2026-12-08T19:05:00+00:00', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-12-08T19:05:00+00:00', '2026-12-08T19:05:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('ad6da94a-2270-5904-a17e-9b7754cede0d', 'Tides and charts', 'A year of tides for the harbor, plus a converter.', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', 'public', 'ac72ca5d-f6b4-5012-ab84-c5eceb448dfd', 'done', '2026-11-22T20:00:00+00:00', '2026-11-22T23:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('ad6da94a-2270-5904-a17e-9b7754cede0d', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', 'owner', '2026-11-22T20:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('ad6da94a-2270-5904-a17e-9b7754cede0d', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', 'crew', '2026-11-22T20:05:00+00:00', true);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('468974be-a81f-5652-91d5-9fd8452d2c45', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', 'Tides and charts', 'public', false, '2026-11-22T20:00:00+00:00', '2026-11-22T20:40:00+00:00', '2026-11-22T20:40:00+00:00', 'claude-opus-5-5', 89, 'keystrokes', 4, 'ad6da94a-2270-5904-a17e-9b7754cede0d');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('9ba16711-db19-5b93-937c-6da95402bdea', '468974be-a81f-5652-91d5-9fd8452d2c45', 1, 'Make a tide table for every day of 2027 with high and low water', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-22T20:02:00+00:00', '2026-11-22T20:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('e8bd5949-36eb-576a-aa45-1d431d581179', '468974be-a81f-5652-91d5-9fd8452d2c45', 2, 'Add heights in feet and moon phases', 'Changed it; the rest is untouched.', 'claude-opus-5-5', 'done', '2026-11-22T20:11:00+00:00', '2026-11-22T20:12:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('8af37490-2924-5953-9aa6-811635f41523', '468974be-a81f-5652-91d5-9fd8452d2c45', 3, 'Sticky header and zebra rows', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-22T20:20:00+00:00', '2026-11-22T20:21:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('a2dac28f-75c4-5eee-9af4-3331d0201c25', '468974be-a81f-5652-91d5-9fd8452d2c45', 4, 'A filter box to search by day', 'Added. It updates as you type.', 'claude-opus-5-5', 'done', '2026-11-22T20:29:00+00:00', '2026-11-22T20:30:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('335616c8-72ca-55a3-a6f5-a73aaa81402d', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', 'Tides and charts', 'public', false, '2026-11-22T20:46:00+00:00', '2026-11-22T21:08:00+00:00', '2026-11-22T21:08:00+00:00', 'claude-opus-5-5', 54, 'keystrokes', 2, 'ad6da94a-2270-5904-a17e-9b7754cede0d');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('f73591e2-5e6e-59e7-b64f-06d36c4335ba', '335616c8-72ca-55a3-a6f5-a73aaa81402d', 1, 'Now a unit converter for knots, nautical miles and so on', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-22T20:48:00+00:00', '2026-11-22T20:49:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('56e49c8f-a0db-5f96-8aa3-eb7f6e390cbf', '335616c8-72ca-55a3-a6f5-a73aaa81402d', 2, 'Make the result big and green', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-22T20:57:00+00:00', '2026-11-22T20:58:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('05309135-dbde-57f9-8643-e6546f2a6bf9', '335616c8-72ca-55a3-a6f5-a73aaa81402d', 'tides.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tide Table</title>
<style>
  :root { --accent: #0369a1; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  table { width: 100%; border-collapse: collapse; font-variant-numeric: tabular-nums; }
  th, td { padding: 8px 14px; text-align: left; border-bottom: 1px solid #edf1f4; }
  thead th { position: sticky; top: 0; background: var(--accent); color: #fff; }
  tbody tr:nth-child(even) { background: #f8fafb; }
</style>
</head>
<body>
<main>
<h1>Tide Table</h1>
<p class="sub">High and low water for the coming year. Type to filter by date.</p>
<input id="f" placeholder="Filter, e.g. Mar or Sat" style="margin-bottom:16px">
<div class="card" style="padding:0;overflow:hidden">
  <table id="t">
    <thead><tr><th>Day</th><th>High</th><th>Height</th><th>Low</th><th>Height</th><th>Moon</th></tr></thead>
    <tbody>
      <tr><td>Fri Jan 01</td><td>00:00</td><td>4.6 ft</td><td>06:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Sat Jan 02</td><td>00:50</td><td>4.5 ft</td><td>07:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 03</td><td>01:40</td><td>4.3 ft</td><td>07:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Jan 04</td><td>02:30</td><td>4.0 ft</td><td>08:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Jan 05</td><td>03:20</td><td>3.6 ft</td><td>09:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Jan 06</td><td>04:10</td><td>3.2 ft</td><td>10:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Jan 07</td><td>05:00</td><td>3.0 ft</td><td>11:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jan 08</td><td>05:50</td><td>2.8 ft</td><td>12:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 09</td><td>06:40</td><td>2.8 ft</td><td>12:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jan 10</td><td>07:30</td><td>3.0 ft</td><td>13:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 11</td><td>08:20</td><td>3.3 ft</td><td>14:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Jan 12</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Jan 13</td><td>10:00</td><td>4.0 ft</td><td>16:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Jan 14</td><td>10:50</td><td>4.4 ft</td><td>17:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 15</td><td>11:40</td><td>4.6 ft</td><td>17:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Sat Jan 16</td><td>12:30</td><td>4.6 ft</td><td>18:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 17</td><td>13:20</td><td>4.5 ft</td><td>19:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jan 18</td><td>14:10</td><td>4.2 ft</td><td>20:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jan 19</td><td>15:00</td><td>3.9 ft</td><td>21:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Jan 20</td><td>15:50</td><td>3.5 ft</td><td>22:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jan 21</td><td>16:40</td><td>3.2 ft</td><td>22:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jan 22</td><td>17:30</td><td>2.9 ft</td><td>23:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jan 23</td><td>18:20</td><td>2.8 ft</td><td>00:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jan 24</td><td>19:10</td><td>2.9 ft</td><td>01:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 25</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jan 26</td><td>20:50</td><td>3.4 ft</td><td>03:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jan 27</td><td>21:40</td><td>3.8 ft</td><td>03:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jan 28</td><td>22:30</td><td>4.1 ft</td><td>04:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jan 29</td><td>23:20</td><td>4.4 ft</td><td>05:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 30</td><td>00:10</td><td>4.6 ft</td><td>06:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 31</td><td>01:00</td><td>4.6 ft</td><td>07:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Mon Feb 01</td><td>01:50</td><td>4.4 ft</td><td>08:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Feb 02</td><td>02:40</td><td>4.2 ft</td><td>08:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Feb 03</td><td>03:30</td><td>3.8 ft</td><td>09:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Feb 04</td><td>04:20</td><td>3.4 ft</td><td>10:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Feb 05</td><td>05:10</td><td>3.1 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Feb 06</td><td>06:00</td><td>2.9 ft</td><td>12:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Feb 07</td><td>06:50</td><td>2.8 ft</td><td>13:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 08</td><td>07:40</td><td>2.9 ft</td><td>13:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Feb 09</td><td>08:30</td><td>3.1 ft</td><td>14:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Feb 10</td><td>09:20</td><td>3.5 ft</td><td>15:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Feb 11</td><td>10:10</td><td>3.8 ft</td><td>16:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Feb 12</td><td>11:00</td><td>4.2 ft</td><td>17:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Feb 13</td><td>11:50</td><td>4.5 ft</td><td>18:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Feb 14</td><td>12:40</td><td>4.6 ft</td><td>18:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Mon Feb 15</td><td>13:30</td><td>4.6 ft</td><td>19:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Feb 16</td><td>14:20</td><td>4.4 ft</td><td>20:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Feb 17</td><td>15:10</td><td>4.1 ft</td><td>21:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Feb 18</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Feb 19</td><td>16:50</td><td>3.3 ft</td><td>23:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Feb 20</td><td>17:40</td><td>3.0 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Feb 21</td><td>18:30</td><td>2.8 ft</td><td>00:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 22</td><td>19:20</td><td>2.8 ft</td><td>01:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Feb 23</td><td>20:10</td><td>2.9 ft</td><td>02:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Feb 24</td><td>21:00</td><td>3.2 ft</td><td>03:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Feb 25</td><td>21:50</td><td>3.6 ft</td><td>04:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Feb 26</td><td>22:40</td><td>3.9 ft</td><td>04:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Feb 27</td><td>23:30</td><td>4.3 ft</td><td>05:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Feb 28</td><td>00:20</td><td>4.5 ft</td><td>06:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Mar 01</td><td>01:10</td><td>4.6 ft</td><td>07:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 02</td><td>02:00</td><td>4.5 ft</td><td>08:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Wed Mar 03</td><td>02:50</td><td>4.3 ft</td><td>09:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Mar 04</td><td>03:40</td><td>4.0 ft</td><td>09:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Mar 05</td><td>04:30</td><td>3.6 ft</td><td>10:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Mar 06</td><td>05:20</td><td>3.3 ft</td><td>11:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Mar 07</td><td>06:10</td><td>3.0 ft</td><td>12:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Mar 08</td><td>07:00</td><td>2.8 ft</td><td>13:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 09</td><td>07:50</td><td>2.8 ft</td><td>14:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Mar 10</td><td>08:40</td><td>3.0 ft</td><td>14:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Mar 11</td><td>09:30</td><td>3.3 ft</td><td>15:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Mar 12</td><td>10:20</td><td>3.6 ft</td><td>16:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Mar 13</td><td>11:10</td><td>4.0 ft</td><td>17:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Mar 14</td><td>12:00</td><td>4.3 ft</td><td>18:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Mar 15</td><td>12:50</td><td>4.5 ft</td><td>19:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 16</td><td>13:40</td><td>4.6 ft</td><td>19:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Wed Mar 17</td><td>14:30</td><td>4.5 ft</td><td>20:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 18</td><td>15:20</td><td>4.2 ft</td><td>21:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Mar 19</td><td>16:10</td><td>3.9 ft</td><td>22:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Mar 20</td><td>17:00</td><td>3.5 ft</td><td>23:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Mar 21</td><td>17:50</td><td>3.2 ft</td><td>00:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Mar 22</td><td>18:40</td><td>2.9 ft</td><td>00:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 23</td><td>19:30</td><td>2.8 ft</td><td>01:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Mar 24</td><td>20:20</td><td>2.8 ft</td><td>02:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 25</td><td>21:10</td><td>3.0 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Mar 26</td><td>22:00</td><td>3.4 ft</td><td>04:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Mar 27</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Mar 28</td><td>23:40</td><td>4.1 ft</td><td>05:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Mar 29</td><td>00:30</td><td>4.4 ft</td><td>06:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 30</td><td>01:20</td><td>4.6 ft</td><td>07:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Mar 31</td><td>02:10</td><td>4.6 ft</td><td>08:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 01</td><td>03:00</td><td>4.4 ft</td><td>09:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Fri Apr 02</td><td>03:50</td><td>4.2 ft</td><td>10:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Apr 03</td><td>04:40</td><td>3.8 ft</td><td>10:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Apr 04</td><td>05:30</td><td>3.4 ft</td><td>11:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Apr 05</td><td>06:20</td><td>3.1 ft</td><td>12:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Apr 06</td><td>07:10</td><td>2.9 ft</td><td>13:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Apr 07</td><td>08:00</td><td>2.8 ft</td><td>14:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 08</td><td>08:50</td><td>2.9 ft</td><td>15:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Apr 09</td><td>09:40</td><td>3.1 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Apr 10</td><td>10:30</td><td>3.4 ft</td><td>16:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Apr 11</td><td>11:20</td><td>3.8 ft</td><td>17:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Apr 12</td><td>12:10</td><td>4.2 ft</td><td>18:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Apr 13</td><td>13:00</td><td>4.4 ft</td><td>19:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Apr 14</td><td>13:50</td><td>4.6 ft</td><td>20:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 15</td><td>14:40</td><td>4.6 ft</td><td>20:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Fri Apr 16</td><td>15:30</td><td>4.4 ft</td><td>21:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Apr 17</td><td>16:20</td><td>4.1 ft</td><td>22:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Apr 18</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Apr 19</td><td>18:00</td><td>3.4 ft</td><td>00:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Apr 20</td><td>18:50</td><td>3.0 ft</td><td>01:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Apr 21</td><td>19:40</td><td>2.8 ft</td><td>01:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 22</td><td>20:30</td><td>2.8 ft</td><td>02:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Apr 23</td><td>21:20</td><td>2.9 ft</td><td>03:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Apr 24</td><td>22:10</td><td>3.2 ft</td><td>04:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Apr 25</td><td>23:00</td><td>3.5 ft</td><td>05:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Apr 26</td><td>23:50</td><td>3.9 ft</td><td>06:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Apr 27</td><td>00:40</td><td>4.2 ft</td><td>06:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Apr 28</td><td>01:30</td><td>4.5 ft</td><td>07:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 29</td><td>02:20</td><td>4.6 ft</td><td>08:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Apr 30</td><td>03:10</td><td>4.5 ft</td><td>09:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 01</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Sun May 02</td><td>04:50</td><td>4.0 ft</td><td>11:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon May 03</td><td>05:40</td><td>3.6 ft</td><td>11:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue May 04</td><td>06:30</td><td>3.3 ft</td><td>12:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed May 05</td><td>07:20</td><td>3.0 ft</td><td>13:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu May 06</td><td>08:10</td><td>2.8 ft</td><td>14:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri May 07</td><td>09:00</td><td>2.8 ft</td><td>15:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat May 08</td><td>09:50</td><td>3.0 ft</td><td>16:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun May 09</td><td>10:40</td><td>3.2 ft</td><td>16:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon May 10</td><td>11:30</td><td>3.6 ft</td><td>17:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue May 11</td><td>12:20</td><td>4.0 ft</td><td>18:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed May 12</td><td>13:10</td><td>4.3 ft</td><td>19:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu May 13</td><td>14:00</td><td>4.5 ft</td><td>20:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri May 14</td><td>14:50</td><td>4.6 ft</td><td>21:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 15</td><td>15:40</td><td>4.5 ft</td><td>21:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Sun May 16</td><td>16:30</td><td>4.3 ft</td><td>22:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon May 17</td><td>17:20</td><td>3.9 ft</td><td>23:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue May 18</td><td>18:10</td><td>3.6 ft</td><td>00:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed May 19</td><td>19:00</td><td>3.2 ft</td><td>01:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu May 20</td><td>19:50</td><td>2.9 ft</td><td>02:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri May 21</td><td>20:40</td><td>2.8 ft</td><td>02:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat May 22</td><td>21:30</td><td>2.8 ft</td><td>03:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun May 23</td><td>22:20</td><td>3.0 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon May 24</td><td>23:10</td><td>3.3 ft</td><td>05:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue May 25</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed May 26</td><td>00:50</td><td>4.1 ft</td><td>07:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu May 27</td><td>01:40</td><td>4.4 ft</td><td>07:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri May 28</td><td>02:30</td><td>4.6 ft</td><td>08:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 29</td><td>03:20</td><td>4.6 ft</td><td>09:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun May 30</td><td>04:10</td><td>4.5 ft</td><td>10:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon May 31</td><td>05:00</td><td>4.2 ft</td><td>11:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Tue Jun 01</td><td>05:50</td><td>3.8 ft</td><td>12:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Jun 02</td><td>06:40</td><td>3.5 ft</td><td>12:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jun 03</td><td>07:30</td><td>3.1 ft</td><td>13:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jun 04</td><td>08:20</td><td>2.9 ft</td><td>14:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jun 05</td><td>09:10</td><td>2.8 ft</td><td>15:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 06</td><td>10:00</td><td>2.9 ft</td><td>16:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 07</td><td>10:50</td><td>3.1 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jun 08</td><td>11:40</td><td>3.4 ft</td><td>17:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jun 09</td><td>12:30</td><td>3.8 ft</td><td>18:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jun 10</td><td>13:20</td><td>4.1 ft</td><td>19:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jun 11</td><td>14:10</td><td>4.4 ft</td><td>20:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 12</td><td>15:00</td><td>4.6 ft</td><td>21:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 13</td><td>15:50</td><td>4.6 ft</td><td>22:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 14</td><td>16:40</td><td>4.4 ft</td><td>22:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Tue Jun 15</td><td>17:30</td><td>4.1 ft</td><td>23:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jun 16</td><td>18:20</td><td>3.8 ft</td><td>00:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jun 17</td><td>19:10</td><td>3.4 ft</td><td>01:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Jun 18</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Jun 19</td><td>20:50</td><td>2.9 ft</td><td>03:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 20</td><td>21:40</td><td>2.8 ft</td><td>03:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jun 21</td><td>22:30</td><td>2.9 ft</td><td>04:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 22</td><td>23:20</td><td>3.1 ft</td><td>05:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Jun 23</td><td>00:10</td><td>3.5 ft</td><td>06:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jun 24</td><td>01:00</td><td>3.9 ft</td><td>07:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jun 25</td><td>01:50</td><td>4.2 ft</td><td>08:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Jun 26</td><td>02:40</td><td>4.5 ft</td><td>08:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 27</td><td>03:30</td><td>4.6 ft</td><td>09:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 28</td><td>04:20</td><td>4.6 ft</td><td>10:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 29</td><td>05:10</td><td>4.4 ft</td><td>11:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Jun 30</td><td>06:00</td><td>4.0 ft</td><td>12:12</td><td>0.9 ft</td><td>🌑</td></tr>
      <tr><td>Thu Jul 01</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Jul 02</td><td>07:40</td><td>3.3 ft</td><td>13:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Jul 03</td><td>08:30</td><td>3.0 ft</td><td>14:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 04</td><td>09:20</td><td>2.8 ft</td><td>15:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 05</td><td>10:10</td><td>2.8 ft</td><td>16:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 06</td><td>11:00</td><td>2.9 ft</td><td>17:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 07</td><td>11:50</td><td>3.2 ft</td><td>18:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Jul 08</td><td>12:40</td><td>3.6 ft</td><td>18:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Jul 09</td><td>13:30</td><td>4.0 ft</td><td>19:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Jul 10</td><td>14:20</td><td>4.3 ft</td><td>20:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jul 11</td><td>15:10</td><td>4.5 ft</td><td>21:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 12</td><td>16:00</td><td>4.6 ft</td><td>22:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jul 13</td><td>16:50</td><td>4.5 ft</td><td>23:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 14</td><td>17:40</td><td>4.3 ft</td><td>23:52</td><td>0.8 ft</td><td>🌕</td></tr>
      <tr><td>Thu Jul 15</td><td>18:30</td><td>4.0 ft</td><td>00:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jul 16</td><td>19:20</td><td>3.6 ft</td><td>01:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Jul 17</td><td>20:10</td><td>3.2 ft</td><td>02:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Jul 18</td><td>21:00</td><td>3.0 ft</td><td>03:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 19</td><td>21:50</td><td>2.8 ft</td><td>04:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 20</td><td>22:40</td><td>2.8 ft</td><td>04:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jul 21</td><td>23:30</td><td>3.0 ft</td><td>05:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jul 22</td><td>00:20</td><td>3.3 ft</td><td>06:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Jul 23</td><td>01:10</td><td>3.7 ft</td><td>07:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Jul 24</td><td>02:00</td><td>4.0 ft</td><td>08:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Jul 25</td><td>02:50</td><td>4.4 ft</td><td>09:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 26</td><td>03:40</td><td>4.6 ft</td><td>09:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jul 27</td><td>04:30</td><td>4.6 ft</td><td>10:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 28</td><td>05:20</td><td>4.5 ft</td><td>11:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jul 29</td><td>06:10</td><td>4.2 ft</td><td>12:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Jul 30</td><td>07:00</td><td>3.9 ft</td><td>13:12</td><td>1.0 ft</td><td>🌑</td></tr>
      <tr><td>Sat Jul 31</td><td>07:50</td><td>3.5 ft</td><td>14:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Aug 01</td><td>08:40</td><td>3.2 ft</td><td>14:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Aug 02</td><td>09:30</td><td>2.9 ft</td><td>15:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 03</td><td>10:20</td><td>2.8 ft</td><td>16:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 04</td><td>11:10</td><td>2.9 ft</td><td>17:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 05</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Aug 06</td><td>12:50</td><td>3.4 ft</td><td>19:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Aug 07</td><td>13:40</td><td>3.8 ft</td><td>19:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Aug 08</td><td>14:30</td><td>4.1 ft</td><td>20:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Aug 09</td><td>15:20</td><td>4.4 ft</td><td>21:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Aug 10</td><td>16:10</td><td>4.6 ft</td><td>22:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 11</td><td>17:00</td><td>4.6 ft</td><td>23:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 12</td><td>17:50</td><td>4.4 ft</td><td>00:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Aug 13</td><td>18:40</td><td>4.2 ft</td><td>00:52</td><td>0.9 ft</td><td>🌕</td></tr>
      <tr><td>Sat Aug 14</td><td>19:30</td><td>3.8 ft</td><td>01:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Aug 15</td><td>20:20</td><td>3.4 ft</td><td>02:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Aug 16</td><td>21:10</td><td>3.1 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Aug 17</td><td>22:00</td><td>2.9 ft</td><td>04:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 18</td><td>22:50</td><td>2.8 ft</td><td>05:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Aug 19</td><td>23:40</td><td>2.9 ft</td><td>05:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 20</td><td>00:30</td><td>3.1 ft</td><td>06:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Aug 21</td><td>01:20</td><td>3.5 ft</td><td>07:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Aug 22</td><td>02:10</td><td>3.8 ft</td><td>08:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Aug 23</td><td>03:00</td><td>4.2 ft</td><td>09:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Aug 24</td><td>03:50</td><td>4.5 ft</td><td>10:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 25</td><td>04:40</td><td>4.6 ft</td><td>10:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 26</td><td>05:30</td><td>4.6 ft</td><td>11:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 27</td><td>06:20</td><td>4.4 ft</td><td>12:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Aug 28</td><td>07:10</td><td>4.1 ft</td><td>13:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Aug 29</td><td>08:00</td><td>3.7 ft</td><td>14:12</td><td>1.1 ft</td><td>🌑</td></tr>
      <tr><td>Mon Aug 30</td><td>08:50</td><td>3.3 ft</td><td>15:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Aug 31</td><td>09:40</td><td>3.0 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Sep 01</td><td>10:30</td><td>2.8 ft</td><td>16:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 02</td><td>11:20</td><td>2.8 ft</td><td>17:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 03</td><td>12:10</td><td>2.9 ft</td><td>18:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 04</td><td>13:00</td><td>3.2 ft</td><td>19:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Sep 05</td><td>13:50</td><td>3.5 ft</td><td>20:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Sep 06</td><td>14:40</td><td>3.9 ft</td><td>20:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Sep 07</td><td>15:30</td><td>4.3 ft</td><td>21:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Sep 08</td><td>16:20</td><td>4.5 ft</td><td>22:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 09</td><td>17:10</td><td>4.6 ft</td><td>23:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 10</td><td>18:00</td><td>4.5 ft</td><td>00:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 11</td><td>18:50</td><td>4.3 ft</td><td>01:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Sep 12</td><td>19:40</td><td>4.0 ft</td><td>01:52</td><td>1.0 ft</td><td>🌕</td></tr>
      <tr><td>Mon Sep 13</td><td>20:30</td><td>3.6 ft</td><td>02:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Sep 14</td><td>21:20</td><td>3.3 ft</td><td>03:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Sep 15</td><td>22:10</td><td>3.0 ft</td><td>04:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Sep 16</td><td>23:00</td><td>2.8 ft</td><td>05:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 17</td><td>23:50</td><td>2.8 ft</td><td>06:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Sep 18</td><td>00:40</td><td>3.0 ft</td><td>06:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Sep 19</td><td>01:30</td><td>3.3 ft</td><td>07:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Sep 20</td><td>02:20</td><td>3.6 ft</td><td>08:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Sep 21</td><td>03:10</td><td>4.0 ft</td><td>09:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Sep 22</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Sep 23</td><td>04:50</td><td>4.5 ft</td><td>11:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 24</td><td>05:40</td><td>4.6 ft</td><td>11:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 25</td><td>06:30</td><td>4.5 ft</td><td>12:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Sep 26</td><td>07:20</td><td>4.3 ft</td><td>13:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Sep 27</td><td>08:10</td><td>3.9 ft</td><td>14:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Sep 28</td><td>09:00</td><td>3.5 ft</td><td>15:12</td><td>1.2 ft</td><td>🌑</td></tr>
      <tr><td>Wed Sep 29</td><td>09:50</td><td>3.2 ft</td><td>16:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Sep 30</td><td>10:40</td><td>2.9 ft</td><td>16:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 01</td><td>11:30</td><td>2.8 ft</td><td>17:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 02</td><td>12:20</td><td>2.8 ft</td><td>18:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 03</td><td>13:10</td><td>3.0 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Oct 04</td><td>14:00</td><td>3.4 ft</td><td>20:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Oct 05</td><td>14:50</td><td>3.7 ft</td><td>21:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Oct 06</td><td>15:40</td><td>4.1 ft</td><td>21:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Oct 07</td><td>16:30</td><td>4.4 ft</td><td>22:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Oct 08</td><td>17:20</td><td>4.6 ft</td><td>23:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 09</td><td>18:10</td><td>4.6 ft</td><td>00:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Oct 10</td><td>19:00</td><td>4.5 ft</td><td>01:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Oct 11</td><td>19:50</td><td>4.2 ft</td><td>02:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Oct 12</td><td>20:40</td><td>3.8 ft</td><td>02:52</td><td>1.1 ft</td><td>🌕</td></tr>
      <tr><td>Wed Oct 13</td><td>21:30</td><td>3.4 ft</td><td>03:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Oct 14</td><td>22:20</td><td>3.1 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Oct 15</td><td>23:10</td><td>2.9 ft</td><td>05:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 16</td><td>00:00</td><td>2.8 ft</td><td>06:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 17</td><td>00:50</td><td>2.9 ft</td><td>07:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Oct 18</td><td>01:40</td><td>3.1 ft</td><td>07:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Oct 19</td><td>02:30</td><td>3.4 ft</td><td>08:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Oct 20</td><td>03:20</td><td>3.8 ft</td><td>09:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Oct 21</td><td>04:10</td><td>4.2 ft</td><td>10:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Oct 22</td><td>05:00</td><td>4.4 ft</td><td>11:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 23</td><td>05:50</td><td>4.6 ft</td><td>12:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Oct 24</td><td>06:40</td><td>4.6 ft</td><td>12:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Oct 25</td><td>07:30</td><td>4.4 ft</td><td>13:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Oct 26</td><td>08:20</td><td>4.1 ft</td><td>14:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Oct 27</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Oct 28</td><td>10:00</td><td>3.4 ft</td><td>16:12</td><td>1.3 ft</td><td>🌑</td></tr>
      <tr><td>Fri Oct 29</td><td>10:50</td><td>3.0 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Oct 30</td><td>11:40</td><td>2.8 ft</td><td>17:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 31</td><td>12:30</td><td>2.8 ft</td><td>18:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 01</td><td>13:20</td><td>2.9 ft</td><td>19:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 02</td><td>14:10</td><td>3.2 ft</td><td>20:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Nov 03</td><td>15:00</td><td>3.5 ft</td><td>21:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Nov 04</td><td>15:50</td><td>3.9 ft</td><td>22:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Nov 05</td><td>16:40</td><td>4.2 ft</td><td>22:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Nov 06</td><td>17:30</td><td>4.5 ft</td><td>23:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Nov 07</td><td>18:20</td><td>4.6 ft</td><td>00:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 08</td><td>19:10</td><td>4.5 ft</td><td>01:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 09</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Nov 10</td><td>20:50</td><td>4.0 ft</td><td>03:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Nov 11</td><td>21:40</td><td>3.6 ft</td><td>03:52</td><td>1.2 ft</td><td>🌕</td></tr>
      <tr><td>Fri Nov 12</td><td>22:30</td><td>3.3 ft</td><td>04:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Nov 13</td><td>23:20</td><td>3.0 ft</td><td>05:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 14</td><td>00:10</td><td>2.8 ft</td><td>06:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 15</td><td>01:00</td><td>2.8 ft</td><td>07:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Nov 16</td><td>01:50</td><td>3.0 ft</td><td>08:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Nov 17</td><td>02:40</td><td>3.2 ft</td><td>08:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Nov 18</td><td>03:30</td><td>3.6 ft</td><td>09:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Nov 19</td><td>04:20</td><td>4.0 ft</td><td>10:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Nov 20</td><td>05:10</td><td>4.3 ft</td><td>11:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Nov 21</td><td>06:00</td><td>4.5 ft</td><td>12:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 22</td><td>06:50</td><td>4.6 ft</td><td>13:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 23</td><td>07:40</td><td>4.5 ft</td><td>13:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Nov 24</td><td>08:30</td><td>4.3 ft</td><td>14:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Nov 25</td><td>09:20</td><td>3.9 ft</td><td>15:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Nov 26</td><td>10:10</td><td>3.6 ft</td><td>16:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Nov 27</td><td>11:00</td><td>3.2 ft</td><td>17:12</td><td>1.4 ft</td><td>🌑</td></tr>
      <tr><td>Sun Nov 28</td><td>11:50</td><td>2.9 ft</td><td>18:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 29</td><td>12:40</td><td>2.8 ft</td><td>18:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Nov 30</td><td>13:30</td><td>2.8 ft</td><td>19:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 01</td><td>14:20</td><td>3.0 ft</td><td>20:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Dec 02</td><td>15:10</td><td>3.3 ft</td><td>21:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Dec 03</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Dec 04</td><td>16:50</td><td>4.1 ft</td><td>23:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Dec 05</td><td>17:40</td><td>4.4 ft</td><td>23:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Dec 06</td><td>18:30</td><td>4.6 ft</td><td>00:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 07</td><td>19:20</td><td>4.6 ft</td><td>01:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 08</td><td>20:10</td><td>4.5 ft</td><td>02:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Dec 09</td><td>21:00</td><td>4.2 ft</td><td>03:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Dec 10</td><td>21:50</td><td>3.9 ft</td><td>04:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Dec 11</td><td>22:40</td><td>3.5 ft</td><td>04:52</td><td>1.3 ft</td><td>🌕</td></tr>
      <tr><td>Sun Dec 12</td><td>23:30</td><td>3.1 ft</td><td>05:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Dec 13</td><td>00:20</td><td>2.9 ft</td><td>06:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 14</td><td>01:10</td><td>2.8 ft</td><td>07:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 15</td><td>02:00</td><td>2.9 ft</td><td>08:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Dec 16</td><td>02:50</td><td>3.1 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Dec 17</td><td>03:40</td><td>3.4 ft</td><td>09:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Dec 18</td><td>04:30</td><td>3.8 ft</td><td>10:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Dec 19</td><td>05:20</td><td>4.1 ft</td><td>11:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Dec 20</td><td>06:10</td><td>4.4 ft</td><td>12:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Dec 21</td><td>07:00</td><td>4.6 ft</td><td>13:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 22</td><td>07:50</td><td>4.6 ft</td><td>14:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Dec 23</td><td>08:40</td><td>4.4 ft</td><td>14:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Dec 24</td><td>09:30</td><td>4.1 ft</td><td>15:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Dec 25</td><td>10:20</td><td>3.8 ft</td><td>16:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Dec 26</td><td>11:10</td><td>3.4 ft</td><td>17:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Dec 27</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td>🌑</td></tr>
      <tr><td>Tue Dec 28</td><td>12:50</td><td>2.9 ft</td><td>19:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 29</td><td>13:40</td><td>2.8 ft</td><td>19:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Dec 30</td><td>14:30</td><td>2.9 ft</td><td>20:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Dec 31</td><td>15:20</td><td>3.1 ft</td><td>21:32</td><td>1.5 ft</td><td></td></tr>
    </tbody>
  </table>
</div>
</main>
<script>
document.getElementById(''f'').oninput=e=>{const v=e.target.value.toLowerCase();document.querySelectorAll(''#t tbody tr'').forEach(r=>r.style.display=r.textContent.toLowerCase().includes(v)?'''':''none'')};
</script>
</body>
</html>
', 39442, 6, 1, '2026-11-22T20:49:00+00:00', '2026-11-22T20:49:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('698f8487-0c15-52b4-8c92-b4a61628b219', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '335616c8-72ca-55a3-a6f5-a73aaa81402d', 'Tide Table 2027', 'file', 'tides.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tide Table</title>
<style>
  :root { --accent: #0369a1; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  table { width: 100%; border-collapse: collapse; font-variant-numeric: tabular-nums; }
  th, td { padding: 8px 14px; text-align: left; border-bottom: 1px solid #edf1f4; }
  thead th { position: sticky; top: 0; background: var(--accent); color: #fff; }
  tbody tr:nth-child(even) { background: #f8fafb; }
</style>
</head>
<body>
<main>
<h1>Tide Table</h1>
<p class="sub">High and low water for the coming year. Type to filter by date.</p>
<input id="f" placeholder="Filter, e.g. Mar or Sat" style="margin-bottom:16px">
<div class="card" style="padding:0;overflow:hidden">
  <table id="t">
    <thead><tr><th>Day</th><th>High</th><th>Height</th><th>Low</th><th>Height</th><th>Moon</th></tr></thead>
    <tbody>
      <tr><td>Fri Jan 01</td><td>00:00</td><td>4.6 ft</td><td>06:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Sat Jan 02</td><td>00:50</td><td>4.5 ft</td><td>07:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 03</td><td>01:40</td><td>4.3 ft</td><td>07:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Jan 04</td><td>02:30</td><td>4.0 ft</td><td>08:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Jan 05</td><td>03:20</td><td>3.6 ft</td><td>09:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Jan 06</td><td>04:10</td><td>3.2 ft</td><td>10:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Jan 07</td><td>05:00</td><td>3.0 ft</td><td>11:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jan 08</td><td>05:50</td><td>2.8 ft</td><td>12:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 09</td><td>06:40</td><td>2.8 ft</td><td>12:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jan 10</td><td>07:30</td><td>3.0 ft</td><td>13:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 11</td><td>08:20</td><td>3.3 ft</td><td>14:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Jan 12</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Jan 13</td><td>10:00</td><td>4.0 ft</td><td>16:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Jan 14</td><td>10:50</td><td>4.4 ft</td><td>17:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 15</td><td>11:40</td><td>4.6 ft</td><td>17:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Sat Jan 16</td><td>12:30</td><td>4.6 ft</td><td>18:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 17</td><td>13:20</td><td>4.5 ft</td><td>19:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jan 18</td><td>14:10</td><td>4.2 ft</td><td>20:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jan 19</td><td>15:00</td><td>3.9 ft</td><td>21:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Jan 20</td><td>15:50</td><td>3.5 ft</td><td>22:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jan 21</td><td>16:40</td><td>3.2 ft</td><td>22:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jan 22</td><td>17:30</td><td>2.9 ft</td><td>23:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jan 23</td><td>18:20</td><td>2.8 ft</td><td>00:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jan 24</td><td>19:10</td><td>2.9 ft</td><td>01:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 25</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jan 26</td><td>20:50</td><td>3.4 ft</td><td>03:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jan 27</td><td>21:40</td><td>3.8 ft</td><td>03:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jan 28</td><td>22:30</td><td>4.1 ft</td><td>04:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jan 29</td><td>23:20</td><td>4.4 ft</td><td>05:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 30</td><td>00:10</td><td>4.6 ft</td><td>06:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 31</td><td>01:00</td><td>4.6 ft</td><td>07:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Mon Feb 01</td><td>01:50</td><td>4.4 ft</td><td>08:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Feb 02</td><td>02:40</td><td>4.2 ft</td><td>08:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Feb 03</td><td>03:30</td><td>3.8 ft</td><td>09:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Feb 04</td><td>04:20</td><td>3.4 ft</td><td>10:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Feb 05</td><td>05:10</td><td>3.1 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Feb 06</td><td>06:00</td><td>2.9 ft</td><td>12:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Feb 07</td><td>06:50</td><td>2.8 ft</td><td>13:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 08</td><td>07:40</td><td>2.9 ft</td><td>13:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Feb 09</td><td>08:30</td><td>3.1 ft</td><td>14:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Feb 10</td><td>09:20</td><td>3.5 ft</td><td>15:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Feb 11</td><td>10:10</td><td>3.8 ft</td><td>16:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Feb 12</td><td>11:00</td><td>4.2 ft</td><td>17:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Feb 13</td><td>11:50</td><td>4.5 ft</td><td>18:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Feb 14</td><td>12:40</td><td>4.6 ft</td><td>18:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Mon Feb 15</td><td>13:30</td><td>4.6 ft</td><td>19:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Feb 16</td><td>14:20</td><td>4.4 ft</td><td>20:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Feb 17</td><td>15:10</td><td>4.1 ft</td><td>21:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Feb 18</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Feb 19</td><td>16:50</td><td>3.3 ft</td><td>23:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Feb 20</td><td>17:40</td><td>3.0 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Feb 21</td><td>18:30</td><td>2.8 ft</td><td>00:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 22</td><td>19:20</td><td>2.8 ft</td><td>01:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Feb 23</td><td>20:10</td><td>2.9 ft</td><td>02:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Feb 24</td><td>21:00</td><td>3.2 ft</td><td>03:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Feb 25</td><td>21:50</td><td>3.6 ft</td><td>04:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Feb 26</td><td>22:40</td><td>3.9 ft</td><td>04:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Feb 27</td><td>23:30</td><td>4.3 ft</td><td>05:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Feb 28</td><td>00:20</td><td>4.5 ft</td><td>06:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Mar 01</td><td>01:10</td><td>4.6 ft</td><td>07:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 02</td><td>02:00</td><td>4.5 ft</td><td>08:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Wed Mar 03</td><td>02:50</td><td>4.3 ft</td><td>09:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Mar 04</td><td>03:40</td><td>4.0 ft</td><td>09:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Mar 05</td><td>04:30</td><td>3.6 ft</td><td>10:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Mar 06</td><td>05:20</td><td>3.3 ft</td><td>11:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Mar 07</td><td>06:10</td><td>3.0 ft</td><td>12:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Mar 08</td><td>07:00</td><td>2.8 ft</td><td>13:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 09</td><td>07:50</td><td>2.8 ft</td><td>14:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Mar 10</td><td>08:40</td><td>3.0 ft</td><td>14:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Mar 11</td><td>09:30</td><td>3.3 ft</td><td>15:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Mar 12</td><td>10:20</td><td>3.6 ft</td><td>16:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Mar 13</td><td>11:10</td><td>4.0 ft</td><td>17:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Mar 14</td><td>12:00</td><td>4.3 ft</td><td>18:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Mar 15</td><td>12:50</td><td>4.5 ft</td><td>19:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 16</td><td>13:40</td><td>4.6 ft</td><td>19:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Wed Mar 17</td><td>14:30</td><td>4.5 ft</td><td>20:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 18</td><td>15:20</td><td>4.2 ft</td><td>21:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Mar 19</td><td>16:10</td><td>3.9 ft</td><td>22:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Mar 20</td><td>17:00</td><td>3.5 ft</td><td>23:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Mar 21</td><td>17:50</td><td>3.2 ft</td><td>00:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Mar 22</td><td>18:40</td><td>2.9 ft</td><td>00:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 23</td><td>19:30</td><td>2.8 ft</td><td>01:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Mar 24</td><td>20:20</td><td>2.8 ft</td><td>02:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 25</td><td>21:10</td><td>3.0 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Mar 26</td><td>22:00</td><td>3.4 ft</td><td>04:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Mar 27</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Mar 28</td><td>23:40</td><td>4.1 ft</td><td>05:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Mar 29</td><td>00:30</td><td>4.4 ft</td><td>06:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 30</td><td>01:20</td><td>4.6 ft</td><td>07:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Mar 31</td><td>02:10</td><td>4.6 ft</td><td>08:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 01</td><td>03:00</td><td>4.4 ft</td><td>09:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Fri Apr 02</td><td>03:50</td><td>4.2 ft</td><td>10:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Apr 03</td><td>04:40</td><td>3.8 ft</td><td>10:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Apr 04</td><td>05:30</td><td>3.4 ft</td><td>11:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Apr 05</td><td>06:20</td><td>3.1 ft</td><td>12:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Apr 06</td><td>07:10</td><td>2.9 ft</td><td>13:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Apr 07</td><td>08:00</td><td>2.8 ft</td><td>14:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 08</td><td>08:50</td><td>2.9 ft</td><td>15:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Apr 09</td><td>09:40</td><td>3.1 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Apr 10</td><td>10:30</td><td>3.4 ft</td><td>16:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Apr 11</td><td>11:20</td><td>3.8 ft</td><td>17:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Apr 12</td><td>12:10</td><td>4.2 ft</td><td>18:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Apr 13</td><td>13:00</td><td>4.4 ft</td><td>19:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Apr 14</td><td>13:50</td><td>4.6 ft</td><td>20:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 15</td><td>14:40</td><td>4.6 ft</td><td>20:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Fri Apr 16</td><td>15:30</td><td>4.4 ft</td><td>21:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Apr 17</td><td>16:20</td><td>4.1 ft</td><td>22:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Apr 18</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Apr 19</td><td>18:00</td><td>3.4 ft</td><td>00:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Apr 20</td><td>18:50</td><td>3.0 ft</td><td>01:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Apr 21</td><td>19:40</td><td>2.8 ft</td><td>01:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 22</td><td>20:30</td><td>2.8 ft</td><td>02:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Apr 23</td><td>21:20</td><td>2.9 ft</td><td>03:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Apr 24</td><td>22:10</td><td>3.2 ft</td><td>04:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Apr 25</td><td>23:00</td><td>3.5 ft</td><td>05:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Apr 26</td><td>23:50</td><td>3.9 ft</td><td>06:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Apr 27</td><td>00:40</td><td>4.2 ft</td><td>06:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Apr 28</td><td>01:30</td><td>4.5 ft</td><td>07:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 29</td><td>02:20</td><td>4.6 ft</td><td>08:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Apr 30</td><td>03:10</td><td>4.5 ft</td><td>09:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 01</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Sun May 02</td><td>04:50</td><td>4.0 ft</td><td>11:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon May 03</td><td>05:40</td><td>3.6 ft</td><td>11:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue May 04</td><td>06:30</td><td>3.3 ft</td><td>12:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed May 05</td><td>07:20</td><td>3.0 ft</td><td>13:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu May 06</td><td>08:10</td><td>2.8 ft</td><td>14:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri May 07</td><td>09:00</td><td>2.8 ft</td><td>15:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat May 08</td><td>09:50</td><td>3.0 ft</td><td>16:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun May 09</td><td>10:40</td><td>3.2 ft</td><td>16:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon May 10</td><td>11:30</td><td>3.6 ft</td><td>17:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue May 11</td><td>12:20</td><td>4.0 ft</td><td>18:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed May 12</td><td>13:10</td><td>4.3 ft</td><td>19:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu May 13</td><td>14:00</td><td>4.5 ft</td><td>20:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri May 14</td><td>14:50</td><td>4.6 ft</td><td>21:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 15</td><td>15:40</td><td>4.5 ft</td><td>21:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Sun May 16</td><td>16:30</td><td>4.3 ft</td><td>22:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon May 17</td><td>17:20</td><td>3.9 ft</td><td>23:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue May 18</td><td>18:10</td><td>3.6 ft</td><td>00:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed May 19</td><td>19:00</td><td>3.2 ft</td><td>01:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu May 20</td><td>19:50</td><td>2.9 ft</td><td>02:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri May 21</td><td>20:40</td><td>2.8 ft</td><td>02:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat May 22</td><td>21:30</td><td>2.8 ft</td><td>03:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun May 23</td><td>22:20</td><td>3.0 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon May 24</td><td>23:10</td><td>3.3 ft</td><td>05:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue May 25</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed May 26</td><td>00:50</td><td>4.1 ft</td><td>07:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu May 27</td><td>01:40</td><td>4.4 ft</td><td>07:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri May 28</td><td>02:30</td><td>4.6 ft</td><td>08:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 29</td><td>03:20</td><td>4.6 ft</td><td>09:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun May 30</td><td>04:10</td><td>4.5 ft</td><td>10:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon May 31</td><td>05:00</td><td>4.2 ft</td><td>11:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Tue Jun 01</td><td>05:50</td><td>3.8 ft</td><td>12:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Jun 02</td><td>06:40</td><td>3.5 ft</td><td>12:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jun 03</td><td>07:30</td><td>3.1 ft</td><td>13:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jun 04</td><td>08:20</td><td>2.9 ft</td><td>14:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jun 05</td><td>09:10</td><td>2.8 ft</td><td>15:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 06</td><td>10:00</td><td>2.9 ft</td><td>16:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 07</td><td>10:50</td><td>3.1 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jun 08</td><td>11:40</td><td>3.4 ft</td><td>17:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jun 09</td><td>12:30</td><td>3.8 ft</td><td>18:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jun 10</td><td>13:20</td><td>4.1 ft</td><td>19:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jun 11</td><td>14:10</td><td>4.4 ft</td><td>20:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 12</td><td>15:00</td><td>4.6 ft</td><td>21:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 13</td><td>15:50</td><td>4.6 ft</td><td>22:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 14</td><td>16:40</td><td>4.4 ft</td><td>22:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Tue Jun 15</td><td>17:30</td><td>4.1 ft</td><td>23:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jun 16</td><td>18:20</td><td>3.8 ft</td><td>00:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jun 17</td><td>19:10</td><td>3.4 ft</td><td>01:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Jun 18</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Jun 19</td><td>20:50</td><td>2.9 ft</td><td>03:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 20</td><td>21:40</td><td>2.8 ft</td><td>03:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jun 21</td><td>22:30</td><td>2.9 ft</td><td>04:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 22</td><td>23:20</td><td>3.1 ft</td><td>05:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Jun 23</td><td>00:10</td><td>3.5 ft</td><td>06:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jun 24</td><td>01:00</td><td>3.9 ft</td><td>07:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jun 25</td><td>01:50</td><td>4.2 ft</td><td>08:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Jun 26</td><td>02:40</td><td>4.5 ft</td><td>08:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 27</td><td>03:30</td><td>4.6 ft</td><td>09:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 28</td><td>04:20</td><td>4.6 ft</td><td>10:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 29</td><td>05:10</td><td>4.4 ft</td><td>11:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Jun 30</td><td>06:00</td><td>4.0 ft</td><td>12:12</td><td>0.9 ft</td><td>🌑</td></tr>
      <tr><td>Thu Jul 01</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Jul 02</td><td>07:40</td><td>3.3 ft</td><td>13:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Jul 03</td><td>08:30</td><td>3.0 ft</td><td>14:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 04</td><td>09:20</td><td>2.8 ft</td><td>15:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 05</td><td>10:10</td><td>2.8 ft</td><td>16:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 06</td><td>11:00</td><td>2.9 ft</td><td>17:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 07</td><td>11:50</td><td>3.2 ft</td><td>18:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Jul 08</td><td>12:40</td><td>3.6 ft</td><td>18:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Jul 09</td><td>13:30</td><td>4.0 ft</td><td>19:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Jul 10</td><td>14:20</td><td>4.3 ft</td><td>20:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jul 11</td><td>15:10</td><td>4.5 ft</td><td>21:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 12</td><td>16:00</td><td>4.6 ft</td><td>22:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jul 13</td><td>16:50</td><td>4.5 ft</td><td>23:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 14</td><td>17:40</td><td>4.3 ft</td><td>23:52</td><td>0.8 ft</td><td>🌕</td></tr>
      <tr><td>Thu Jul 15</td><td>18:30</td><td>4.0 ft</td><td>00:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jul 16</td><td>19:20</td><td>3.6 ft</td><td>01:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Jul 17</td><td>20:10</td><td>3.2 ft</td><td>02:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Jul 18</td><td>21:00</td><td>3.0 ft</td><td>03:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 19</td><td>21:50</td><td>2.8 ft</td><td>04:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 20</td><td>22:40</td><td>2.8 ft</td><td>04:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jul 21</td><td>23:30</td><td>3.0 ft</td><td>05:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jul 22</td><td>00:20</td><td>3.3 ft</td><td>06:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Jul 23</td><td>01:10</td><td>3.7 ft</td><td>07:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Jul 24</td><td>02:00</td><td>4.0 ft</td><td>08:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Jul 25</td><td>02:50</td><td>4.4 ft</td><td>09:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 26</td><td>03:40</td><td>4.6 ft</td><td>09:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jul 27</td><td>04:30</td><td>4.6 ft</td><td>10:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 28</td><td>05:20</td><td>4.5 ft</td><td>11:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jul 29</td><td>06:10</td><td>4.2 ft</td><td>12:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Jul 30</td><td>07:00</td><td>3.9 ft</td><td>13:12</td><td>1.0 ft</td><td>🌑</td></tr>
      <tr><td>Sat Jul 31</td><td>07:50</td><td>3.5 ft</td><td>14:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Aug 01</td><td>08:40</td><td>3.2 ft</td><td>14:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Aug 02</td><td>09:30</td><td>2.9 ft</td><td>15:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 03</td><td>10:20</td><td>2.8 ft</td><td>16:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 04</td><td>11:10</td><td>2.9 ft</td><td>17:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 05</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Aug 06</td><td>12:50</td><td>3.4 ft</td><td>19:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Aug 07</td><td>13:40</td><td>3.8 ft</td><td>19:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Aug 08</td><td>14:30</td><td>4.1 ft</td><td>20:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Aug 09</td><td>15:20</td><td>4.4 ft</td><td>21:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Aug 10</td><td>16:10</td><td>4.6 ft</td><td>22:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 11</td><td>17:00</td><td>4.6 ft</td><td>23:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 12</td><td>17:50</td><td>4.4 ft</td><td>00:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Aug 13</td><td>18:40</td><td>4.2 ft</td><td>00:52</td><td>0.9 ft</td><td>🌕</td></tr>
      <tr><td>Sat Aug 14</td><td>19:30</td><td>3.8 ft</td><td>01:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Aug 15</td><td>20:20</td><td>3.4 ft</td><td>02:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Aug 16</td><td>21:10</td><td>3.1 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Aug 17</td><td>22:00</td><td>2.9 ft</td><td>04:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 18</td><td>22:50</td><td>2.8 ft</td><td>05:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Aug 19</td><td>23:40</td><td>2.9 ft</td><td>05:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 20</td><td>00:30</td><td>3.1 ft</td><td>06:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Aug 21</td><td>01:20</td><td>3.5 ft</td><td>07:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Aug 22</td><td>02:10</td><td>3.8 ft</td><td>08:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Aug 23</td><td>03:00</td><td>4.2 ft</td><td>09:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Aug 24</td><td>03:50</td><td>4.5 ft</td><td>10:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 25</td><td>04:40</td><td>4.6 ft</td><td>10:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 26</td><td>05:30</td><td>4.6 ft</td><td>11:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 27</td><td>06:20</td><td>4.4 ft</td><td>12:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Aug 28</td><td>07:10</td><td>4.1 ft</td><td>13:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Aug 29</td><td>08:00</td><td>3.7 ft</td><td>14:12</td><td>1.1 ft</td><td>🌑</td></tr>
      <tr><td>Mon Aug 30</td><td>08:50</td><td>3.3 ft</td><td>15:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Aug 31</td><td>09:40</td><td>3.0 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Sep 01</td><td>10:30</td><td>2.8 ft</td><td>16:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 02</td><td>11:20</td><td>2.8 ft</td><td>17:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 03</td><td>12:10</td><td>2.9 ft</td><td>18:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 04</td><td>13:00</td><td>3.2 ft</td><td>19:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Sep 05</td><td>13:50</td><td>3.5 ft</td><td>20:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Sep 06</td><td>14:40</td><td>3.9 ft</td><td>20:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Sep 07</td><td>15:30</td><td>4.3 ft</td><td>21:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Sep 08</td><td>16:20</td><td>4.5 ft</td><td>22:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 09</td><td>17:10</td><td>4.6 ft</td><td>23:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 10</td><td>18:00</td><td>4.5 ft</td><td>00:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 11</td><td>18:50</td><td>4.3 ft</td><td>01:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Sep 12</td><td>19:40</td><td>4.0 ft</td><td>01:52</td><td>1.0 ft</td><td>🌕</td></tr>
      <tr><td>Mon Sep 13</td><td>20:30</td><td>3.6 ft</td><td>02:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Sep 14</td><td>21:20</td><td>3.3 ft</td><td>03:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Sep 15</td><td>22:10</td><td>3.0 ft</td><td>04:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Sep 16</td><td>23:00</td><td>2.8 ft</td><td>05:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 17</td><td>23:50</td><td>2.8 ft</td><td>06:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Sep 18</td><td>00:40</td><td>3.0 ft</td><td>06:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Sep 19</td><td>01:30</td><td>3.3 ft</td><td>07:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Sep 20</td><td>02:20</td><td>3.6 ft</td><td>08:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Sep 21</td><td>03:10</td><td>4.0 ft</td><td>09:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Sep 22</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Sep 23</td><td>04:50</td><td>4.5 ft</td><td>11:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 24</td><td>05:40</td><td>4.6 ft</td><td>11:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 25</td><td>06:30</td><td>4.5 ft</td><td>12:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Sep 26</td><td>07:20</td><td>4.3 ft</td><td>13:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Sep 27</td><td>08:10</td><td>3.9 ft</td><td>14:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Sep 28</td><td>09:00</td><td>3.5 ft</td><td>15:12</td><td>1.2 ft</td><td>🌑</td></tr>
      <tr><td>Wed Sep 29</td><td>09:50</td><td>3.2 ft</td><td>16:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Sep 30</td><td>10:40</td><td>2.9 ft</td><td>16:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 01</td><td>11:30</td><td>2.8 ft</td><td>17:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 02</td><td>12:20</td><td>2.8 ft</td><td>18:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 03</td><td>13:10</td><td>3.0 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Oct 04</td><td>14:00</td><td>3.4 ft</td><td>20:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Oct 05</td><td>14:50</td><td>3.7 ft</td><td>21:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Oct 06</td><td>15:40</td><td>4.1 ft</td><td>21:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Oct 07</td><td>16:30</td><td>4.4 ft</td><td>22:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Oct 08</td><td>17:20</td><td>4.6 ft</td><td>23:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 09</td><td>18:10</td><td>4.6 ft</td><td>00:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Oct 10</td><td>19:00</td><td>4.5 ft</td><td>01:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Oct 11</td><td>19:50</td><td>4.2 ft</td><td>02:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Oct 12</td><td>20:40</td><td>3.8 ft</td><td>02:52</td><td>1.1 ft</td><td>🌕</td></tr>
      <tr><td>Wed Oct 13</td><td>21:30</td><td>3.4 ft</td><td>03:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Oct 14</td><td>22:20</td><td>3.1 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Oct 15</td><td>23:10</td><td>2.9 ft</td><td>05:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 16</td><td>00:00</td><td>2.8 ft</td><td>06:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 17</td><td>00:50</td><td>2.9 ft</td><td>07:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Oct 18</td><td>01:40</td><td>3.1 ft</td><td>07:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Oct 19</td><td>02:30</td><td>3.4 ft</td><td>08:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Oct 20</td><td>03:20</td><td>3.8 ft</td><td>09:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Oct 21</td><td>04:10</td><td>4.2 ft</td><td>10:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Oct 22</td><td>05:00</td><td>4.4 ft</td><td>11:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 23</td><td>05:50</td><td>4.6 ft</td><td>12:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Oct 24</td><td>06:40</td><td>4.6 ft</td><td>12:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Oct 25</td><td>07:30</td><td>4.4 ft</td><td>13:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Oct 26</td><td>08:20</td><td>4.1 ft</td><td>14:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Oct 27</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Oct 28</td><td>10:00</td><td>3.4 ft</td><td>16:12</td><td>1.3 ft</td><td>🌑</td></tr>
      <tr><td>Fri Oct 29</td><td>10:50</td><td>3.0 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Oct 30</td><td>11:40</td><td>2.8 ft</td><td>17:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 31</td><td>12:30</td><td>2.8 ft</td><td>18:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 01</td><td>13:20</td><td>2.9 ft</td><td>19:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 02</td><td>14:10</td><td>3.2 ft</td><td>20:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Nov 03</td><td>15:00</td><td>3.5 ft</td><td>21:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Nov 04</td><td>15:50</td><td>3.9 ft</td><td>22:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Nov 05</td><td>16:40</td><td>4.2 ft</td><td>22:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Nov 06</td><td>17:30</td><td>4.5 ft</td><td>23:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Nov 07</td><td>18:20</td><td>4.6 ft</td><td>00:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 08</td><td>19:10</td><td>4.5 ft</td><td>01:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 09</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Nov 10</td><td>20:50</td><td>4.0 ft</td><td>03:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Nov 11</td><td>21:40</td><td>3.6 ft</td><td>03:52</td><td>1.2 ft</td><td>🌕</td></tr>
      <tr><td>Fri Nov 12</td><td>22:30</td><td>3.3 ft</td><td>04:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Nov 13</td><td>23:20</td><td>3.0 ft</td><td>05:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 14</td><td>00:10</td><td>2.8 ft</td><td>06:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 15</td><td>01:00</td><td>2.8 ft</td><td>07:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Nov 16</td><td>01:50</td><td>3.0 ft</td><td>08:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Nov 17</td><td>02:40</td><td>3.2 ft</td><td>08:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Nov 18</td><td>03:30</td><td>3.6 ft</td><td>09:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Nov 19</td><td>04:20</td><td>4.0 ft</td><td>10:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Nov 20</td><td>05:10</td><td>4.3 ft</td><td>11:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Nov 21</td><td>06:00</td><td>4.5 ft</td><td>12:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 22</td><td>06:50</td><td>4.6 ft</td><td>13:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 23</td><td>07:40</td><td>4.5 ft</td><td>13:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Nov 24</td><td>08:30</td><td>4.3 ft</td><td>14:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Nov 25</td><td>09:20</td><td>3.9 ft</td><td>15:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Nov 26</td><td>10:10</td><td>3.6 ft</td><td>16:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Nov 27</td><td>11:00</td><td>3.2 ft</td><td>17:12</td><td>1.4 ft</td><td>🌑</td></tr>
      <tr><td>Sun Nov 28</td><td>11:50</td><td>2.9 ft</td><td>18:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 29</td><td>12:40</td><td>2.8 ft</td><td>18:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Nov 30</td><td>13:30</td><td>2.8 ft</td><td>19:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 01</td><td>14:20</td><td>3.0 ft</td><td>20:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Dec 02</td><td>15:10</td><td>3.3 ft</td><td>21:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Dec 03</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Dec 04</td><td>16:50</td><td>4.1 ft</td><td>23:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Dec 05</td><td>17:40</td><td>4.4 ft</td><td>23:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Dec 06</td><td>18:30</td><td>4.6 ft</td><td>00:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 07</td><td>19:20</td><td>4.6 ft</td><td>01:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 08</td><td>20:10</td><td>4.5 ft</td><td>02:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Dec 09</td><td>21:00</td><td>4.2 ft</td><td>03:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Dec 10</td><td>21:50</td><td>3.9 ft</td><td>04:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Dec 11</td><td>22:40</td><td>3.5 ft</td><td>04:52</td><td>1.3 ft</td><td>🌕</td></tr>
      <tr><td>Sun Dec 12</td><td>23:30</td><td>3.1 ft</td><td>05:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Dec 13</td><td>00:20</td><td>2.9 ft</td><td>06:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 14</td><td>01:10</td><td>2.8 ft</td><td>07:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 15</td><td>02:00</td><td>2.9 ft</td><td>08:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Dec 16</td><td>02:50</td><td>3.1 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Dec 17</td><td>03:40</td><td>3.4 ft</td><td>09:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Dec 18</td><td>04:30</td><td>3.8 ft</td><td>10:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Dec 19</td><td>05:20</td><td>4.1 ft</td><td>11:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Dec 20</td><td>06:10</td><td>4.4 ft</td><td>12:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Dec 21</td><td>07:00</td><td>4.6 ft</td><td>13:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 22</td><td>07:50</td><td>4.6 ft</td><td>14:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Dec 23</td><td>08:40</td><td>4.4 ft</td><td>14:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Dec 24</td><td>09:30</td><td>4.1 ft</td><td>15:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Dec 25</td><td>10:20</td><td>3.8 ft</td><td>16:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Dec 26</td><td>11:10</td><td>3.4 ft</td><td>17:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Dec 27</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td>🌑</td></tr>
      <tr><td>Tue Dec 28</td><td>12:50</td><td>2.9 ft</td><td>19:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 29</td><td>13:40</td><td>2.8 ft</td><td>19:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Dec 30</td><td>14:30</td><td>2.9 ft</td><td>20:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Dec 31</td><td>15:20</td><td>3.1 ft</td><td>21:32</td><td>1.5 ft</td><td></td></tr>
    </tbody>
  </table>
</div>
</main>
<script>
document.getElementById(''f'').oninput=e=>{const v=e.target.value.toLowerCase();document.querySelectorAll(''#t tbody tr'').forEach(r=>r.style.display=r.textContent.toLowerCase().includes(v)?'''':''none'')};
</script>
</body>
</html>
', 'public', '2026-11-22T20:51:00+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('a4e4799a-8e58-506d-9ce4-3baaebed807a', '335616c8-72ca-55a3-a6f5-a73aaa81402d', 'converter.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sea Converter</title>
<style>
  :root { --accent: #0f766e; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; } .out { grid-column: span 2; font-size: 30px; font-weight: 800; color: var(--accent); }
</style>
</head>
<body>
<main>
<h1>Sea Converter</h1><p class="sub">Knots to miles per hour, nautical miles to kilometres, and the rest.</p>
<div class="card grid"><select id="k"><option>length</option><option>speed</option><option>weight</option></select><input id="x" type="number" value="12"><select id="a"></select><select id="b"></select><div id="o" class="out"></div></div>
</main>
<script>
const U = { length: { m: 1, km: 1000, mi: 1609.344, ft: 0.3048, nmi: 1852 }, speed: { ''m/s'': 1, ''km/h'': 1 / 3.6, mph: 0.44704, knots: 0.514444 }, weight: { kg: 1, lb: 0.453592, oz: 0.0283495, t: 1000 } };
const kind = document.getElementById(''k''), a = document.getElementById(''a''), b = document.getElementById(''b''), x = document.getElementById(''x''), out = document.getElementById(''o'');
function fill() { for (const s of [a, b]) s.innerHTML = Object.keys(U[kind.value]).map((u) => `<option>${u}</option>`).join(''''); b.selectedIndex = 1; go(); }
function go() { const u = U[kind.value]; out.textContent = (+x.value * u[a.value] / u[b.value]).toLocaleString(undefined, { maximumFractionDigits: 4 }) + '' '' + b.value; }
kind.onchange = fill; [a, b, x].forEach((e) => e.oninput = go); fill();
</script>
</body>
</html>
', 2499, 3, 2, '2026-11-22T20:58:00+00:00', '2026-11-22T20:58:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('4a67a8ba-6014-5d24-892b-69ba2e068ecf', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '335616c8-72ca-55a3-a6f5-a73aaa81402d', 'Sea Converter', 'file', 'converter.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sea Converter</title>
<style>
  :root { --accent: #0f766e; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; } .out { grid-column: span 2; font-size: 30px; font-weight: 800; color: var(--accent); }
</style>
</head>
<body>
<main>
<h1>Sea Converter</h1><p class="sub">Knots to miles per hour, nautical miles to kilometres, and the rest.</p>
<div class="card grid"><select id="k"><option>length</option><option>speed</option><option>weight</option></select><input id="x" type="number" value="12"><select id="a"></select><select id="b"></select><div id="o" class="out"></div></div>
</main>
<script>
const U = { length: { m: 1, km: 1000, mi: 1609.344, ft: 0.3048, nmi: 1852 }, speed: { ''m/s'': 1, ''km/h'': 1 / 3.6, mph: 0.44704, knots: 0.514444 }, weight: { kg: 1, lb: 0.453592, oz: 0.0283495, t: 1000 } };
const kind = document.getElementById(''k''), a = document.getElementById(''a''), b = document.getElementById(''b''), x = document.getElementById(''x''), out = document.getElementById(''o'');
function fill() { for (const s of [a, b]) s.innerHTML = Object.keys(U[kind.value]).map((u) => `<option>${u}</option>`).join(''''); b.selectedIndex = 1; go(); }
function go() { const u = U[kind.value]; out.textContent = (+x.value * u[a.value] / u[b.value]).toLocaleString(undefined, { maximumFractionDigits: 4 }) + '' '' + b.value; }
kind.onchange = fill; [a, b, x].forEach((e) => e.oninput = go); fill();
</script>
</body>
</html>
', 'public', '2026-11-22T21:00:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('6482402c-cff1-560d-bf7e-6aab88bcdd34', '468974be-a81f-5652-91d5-9fd8452d2c45', 'ad6da94a-2270-5904-a17e-9b7754cede0d', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', 'A filter box to search by day', true, true, '2026-11-22T20:28:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('cb29035a-7b9f-51ef-a00a-9ee0462b30f1', '6482402c-cff1-560d-bf7e-6aab88bcdd34', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '468974be-a81f-5652-91d5-9fd8452d2c45', '2026-11-22T20:29:00+00:00', true, 'a2dac28f-75c4-5eee-9af4-3331d0201c25', '2026-11-22T20:29:00+00:00');
insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ('ad6da94a-2270-5904-a17e-9b7754cede0d', '8af37490-2924-5953-9aa6-811635f41523', 'This reply missed the keyboard part', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-22T20:22:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('0cbf9412-d52c-5a60-86f5-5890496e31fa', 'Pixel playground', 'Painting and colour tools.', '1372a18c-277f-5074-adb9-b86269fd65dd', 'public', '924f1e09-6919-5a3d-b669-c5075e0d4d4f', 'open', '2026-11-28T20:00:00+00:00', '2026-11-28T23:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('0cbf9412-d52c-5a60-86f5-5890496e31fa', '1372a18c-277f-5074-adb9-b86269fd65dd', 'owner', '2026-11-28T20:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('0cbf9412-d52c-5a60-86f5-5890496e31fa', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', 'crew', '2026-11-28T20:05:00+00:00', true);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('0cbf9412-d52c-5a60-86f5-5890496e31fa', '9b367d50-52c5-5e18-8215-df84c2d63a43', 'crew', '2026-11-28T20:05:00+00:00', false);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('672ed438-7e8f-5089-a88f-4e1faa368cbb', '1372a18c-277f-5074-adb9-b86269fd65dd', 'Pixel playground', 'public', false, '2026-11-28T20:00:00+00:00', '2026-11-28T20:40:00+00:00', '2026-11-28T20:40:00+00:00', 'claude-opus-5-5', 51, 'keystrokes', 4, '0cbf9412-d52c-5a60-86f5-5890496e31fa');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('50b30f62-71c7-554e-b0c2-3d2041edf994', '672ed438-7e8f-5089-a88f-4e1faa368cbb', 1, 'A 24 by 24 pixel painting pad, click and drag to paint', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-28T20:02:00+00:00', '2026-11-28T20:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('38f7f07a-1d0b-5a02-857e-4592d42b0def', '672ed438-7e8f-5089-a88f-4e1faa368cbb', 2, 'Add an eight colour palette and a clear button', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-28T20:11:00+00:00', '2026-11-28T20:12:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('1ea12d8e-ba3f-588d-8bc0-78383bcbd50d', '672ed438-7e8f-5089-a88f-4e1faa368cbb', 3, 'Outline the selected colour', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-28T20:20:00+00:00', '2026-11-28T20:21:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('77187cc9-8b4c-5f8c-be2e-c22a0b79743e', '672ed438-7e8f-5089-a88f-4e1faa368cbb', 4, 'Now a palette generator, space for a new one', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-28T20:29:00+00:00', '2026-11-28T20:30:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('e1758ad4-c500-52d7-942f-c104e68eeaa6', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', 'Pixel playground', 'public', false, '2026-11-28T20:46:00+00:00', '2026-11-28T21:08:00+00:00', '2026-11-28T21:08:00+00:00', 'claude-opus-5-5', 68, 'keystrokes', 2, '0cbf9412-d52c-5a60-86f5-5890496e31fa');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('7c5f1adf-9943-5437-9f0b-1fa0926ba9a8', 'e1758ad4-c500-52d7-942f-c104e68eeaa6', 1, 'Let me pick analogous, complementary or triadic', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-28T20:48:00+00:00', '2026-11-28T20:49:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('a9fa8b02-8b53-5df6-83c5-14e563836222', 'e1758ad4-c500-52d7-942f-c104e68eeaa6', 2, 'Click a swatch to copy its colour', 'Added. It updates as you type.', 'claude-opus-5-5', 'done', '2026-11-28T20:57:00+00:00', '2026-11-28T20:58:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('e5d5823a-7fe6-5e2d-b014-833a697109ba', 'e1758ad4-c500-52d7-942f-c104e68eeaa6', 'pixel-pad.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Pixel Pad</title>
<style>
  :root { --accent: #db2777; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .g { display: grid; grid-template-columns: repeat(24, 1fr); width: 100%; max-width: 480px; aspect-ratio: 1; margin: 0 auto 16px; background: #f1f4f6; user-select: none; }
  .px { border: 1px solid #fff; }
  .tools { display: flex; justify-content: space-between; align-items: center; }
  .pal { display: flex; gap: 8px; } .pc { width: 32px; height: 32px; padding: 0; border-radius: 8px; box-shadow: inset 0 0 0 1px rgba(0,0,0,.15); } .pc.on { outline: 3px solid var(--accent); outline-offset: 2px; }
</style>
</head>
<body>
<main>
<h1>Pixel Pad</h1><p class="sub">Click and drag to paint. Pick a colour below.</p><div class="card"><div id="g" class="g"></div><div class="tools"><div id="pal" class="pal"></div><button id="clear" class="ghost">Clear</button></div></div>
</main>
<script>
const N = 24, grid = document.getElementById(''g''), pal = document.getElementById(''pal'');
const COLORS = [''#14202b'', ''#ffffff'', ''#e0533f'', ''#f6c945'', ''#16a34a'', ''#2563eb'', ''#7c3aed'', ''#f472b6''];
let color = COLORS[0], down = false;
COLORS.forEach((c, i) => { const b = document.createElement(''button''); b.style.background = c; b.className = ''pc'' + (i ? '''' : '' on''); b.onclick = () => { color = c; document.querySelectorAll(''.pc'').forEach((x) => x.classList.toggle(''on'', x === b)); }; pal.append(b); });
for (let i = 0; i < N * N; i++) {
  const c = document.createElement(''div''); c.className = ''px'';
  c.onmousedown = () => { down = true; c.style.background = color; };
  c.onmouseenter = () => { if (down) c.style.background = color; };
  grid.append(c);
}
document.onmouseup = () => down = false;
document.getElementById(''clear'').onclick = () => document.querySelectorAll(''.px'').forEach((p) => p.style.background = '''');
</script>
</body>
</html>
', 2864, 5, 1, '2026-11-28T20:49:00+00:00', '2026-11-28T20:49:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('48659ff1-eebb-58e2-93e2-d87d5a3111cd', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', 'e1758ad4-c500-52d7-942f-c104e68eeaa6', 'Pixel Pad', 'file', 'pixel-pad.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Pixel Pad</title>
<style>
  :root { --accent: #db2777; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .g { display: grid; grid-template-columns: repeat(24, 1fr); width: 100%; max-width: 480px; aspect-ratio: 1; margin: 0 auto 16px; background: #f1f4f6; user-select: none; }
  .px { border: 1px solid #fff; }
  .tools { display: flex; justify-content: space-between; align-items: center; }
  .pal { display: flex; gap: 8px; } .pc { width: 32px; height: 32px; padding: 0; border-radius: 8px; box-shadow: inset 0 0 0 1px rgba(0,0,0,.15); } .pc.on { outline: 3px solid var(--accent); outline-offset: 2px; }
</style>
</head>
<body>
<main>
<h1>Pixel Pad</h1><p class="sub">Click and drag to paint. Pick a colour below.</p><div class="card"><div id="g" class="g"></div><div class="tools"><div id="pal" class="pal"></div><button id="clear" class="ghost">Clear</button></div></div>
</main>
<script>
const N = 24, grid = document.getElementById(''g''), pal = document.getElementById(''pal'');
const COLORS = [''#14202b'', ''#ffffff'', ''#e0533f'', ''#f6c945'', ''#16a34a'', ''#2563eb'', ''#7c3aed'', ''#f472b6''];
let color = COLORS[0], down = false;
COLORS.forEach((c, i) => { const b = document.createElement(''button''); b.style.background = c; b.className = ''pc'' + (i ? '''' : '' on''); b.onclick = () => { color = c; document.querySelectorAll(''.pc'').forEach((x) => x.classList.toggle(''on'', x === b)); }; pal.append(b); });
for (let i = 0; i < N * N; i++) {
  const c = document.createElement(''div''); c.className = ''px'';
  c.onmousedown = () => { down = true; c.style.background = color; };
  c.onmouseenter = () => { if (down) c.style.background = color; };
  grid.append(c);
}
document.onmouseup = () => down = false;
document.getElementById(''clear'').onclick = () => document.querySelectorAll(''.px'').forEach((p) => p.style.background = '''');
</script>
</body>
</html>
', 'public', '2026-11-28T20:51:00+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('27d793a6-1ab6-5d88-8087-0c3f4806161a', 'e1758ad4-c500-52d7-942f-c104e68eeaa6', 'palette.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Palette Roller</title>
<style>
  :root { --accent: #2563eb; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .row { display: flex; gap: 10px; margin-bottom: 18px; }
  .sw { display: grid; grid-template-columns: repeat(5, 1fr); gap: 10px; }
  .swatch { height: 160px; border-radius: 14px; display: flex; align-items: flex-end; padding: 10px; color: #fff; font: 600 12px ui-monospace, monospace; }
  .swatch span { background: rgba(0,0,0,.35); padding: 3px 6px; border-radius: 6px; }
</style>
</head>
<body>
<main>
<h1>Palette Roller</h1>
<p class="sub">Press space for a new palette. Click a colour to copy it.</p>
<div class="card">
  <div class="row"><select id="scheme"><option>analogous</option><option>complementary</option><option>triadic</option></select><button id="roll">Roll</button></div>
  <div id="sw" class="sw"></div>
</div>
</main>
<script>
const sw = document.getElementById(''sw'');
function hsl(h, s, l) { return `hsl(${h} ${s}% ${l}%)`; }
function roll() {
  const base = Math.random() * 360, scheme = document.getElementById(''scheme'').value;
  const offsets = { analogous: [0, 25, 50, -25, -50], complementary: [0, 180, 15, 195, -15], triadic: [0, 120, 240, 60, 300] }[scheme];
  sw.innerHTML = '''';
  offsets.forEach((o, i) => {
    const h = (base + o + 360) % 360, l = 38 + i * 9, c = hsl(Math.round(h), 70, l);
    const d = document.createElement(''button'');
    d.className = ''swatch''; d.style.background = c; d.title = ''Copy '' + c;
    d.innerHTML = `<span>${c}</span>`;
    d.onclick = () => { navigator.clipboard?.writeText(c); d.querySelector(''span'').textContent = ''Copied!''; setTimeout(() => d.querySelector(''span'').textContent = c, 900); };
    sw.append(d);
  });
}
document.getElementById(''roll'').onclick = roll;
document.getElementById(''scheme'').onchange = roll;
document.addEventListener(''keydown'', (e) => { if (e.key === '' '') { e.preventDefault(); roll(); } });
roll();
</script>
</body>
</html>
', 2955, 6, 2, '2026-11-28T20:58:00+00:00', '2026-11-28T20:58:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('2f0adb90-ab7c-509c-9711-8ded34d8a627', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', 'e1758ad4-c500-52d7-942f-c104e68eeaa6', 'Palette Roller', 'file', 'palette.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Palette Roller</title>
<style>
  :root { --accent: #2563eb; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .row { display: flex; gap: 10px; margin-bottom: 18px; }
  .sw { display: grid; grid-template-columns: repeat(5, 1fr); gap: 10px; }
  .swatch { height: 160px; border-radius: 14px; display: flex; align-items: flex-end; padding: 10px; color: #fff; font: 600 12px ui-monospace, monospace; }
  .swatch span { background: rgba(0,0,0,.35); padding: 3px 6px; border-radius: 6px; }
</style>
</head>
<body>
<main>
<h1>Palette Roller</h1>
<p class="sub">Press space for a new palette. Click a colour to copy it.</p>
<div class="card">
  <div class="row"><select id="scheme"><option>analogous</option><option>complementary</option><option>triadic</option></select><button id="roll">Roll</button></div>
  <div id="sw" class="sw"></div>
</div>
</main>
<script>
const sw = document.getElementById(''sw'');
function hsl(h, s, l) { return `hsl(${h} ${s}% ${l}%)`; }
function roll() {
  const base = Math.random() * 360, scheme = document.getElementById(''scheme'').value;
  const offsets = { analogous: [0, 25, 50, -25, -50], complementary: [0, 180, 15, 195, -15], triadic: [0, 120, 240, 60, 300] }[scheme];
  sw.innerHTML = '''';
  offsets.forEach((o, i) => {
    const h = (base + o + 360) % 360, l = 38 + i * 9, c = hsl(Math.round(h), 70, l);
    const d = document.createElement(''button'');
    d.className = ''swatch''; d.style.background = c; d.title = ''Copy '' + c;
    d.innerHTML = `<span>${c}</span>`;
    d.onclick = () => { navigator.clipboard?.writeText(c); d.querySelector(''span'').textContent = ''Copied!''; setTimeout(() => d.querySelector(''span'').textContent = c, 900); };
    sw.append(d);
  });
}
document.getElementById(''roll'').onclick = roll;
document.getElementById(''scheme'').onchange = roll;
document.addEventListener(''keydown'', (e) => { if (e.key === '' '') { e.preventDefault(); roll(); } });
roll();
</script>
</body>
</html>
', 'public', '2026-11-28T21:00:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('88bccbc2-8de9-55c6-a55a-294810cec365', '672ed438-7e8f-5089-a88f-4e1faa368cbb', '0cbf9412-d52c-5a60-86f5-5890496e31fa', '9b367d50-52c5-5e18-8215-df84c2d63a43', 'Now a palette generator, space for a new one', true, true, '2026-11-28T20:28:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('28e0296d-4099-534e-b1a5-37b642a458d6', '88bccbc2-8de9-55c6-a55a-294810cec365', '9b367d50-52c5-5e18-8215-df84c2d63a43', '1372a18c-277f-5074-adb9-b86269fd65dd', '672ed438-7e8f-5089-a88f-4e1faa368cbb', '2026-11-28T20:29:00+00:00', true, '77187cc9-8b4c-5f8c-be2e-c22a0b79743e', '2026-11-28T20:29:00+00:00');
insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ('0cbf9412-d52c-5a60-86f5-5890496e31fa', '1ea12d8e-ba3f-588d-8bc0-78383bcbd50d', 'This reply missed the keyboard part', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-11-28T20:22:00+00:00');
insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ('0cbf9412-d52c-5a60-86f5-5890496e31fa', 'published', 'Painting and colour tools.', '2026-11-28T21:14:00+00:00', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-28T21:14:00+00:00', '2026-11-28T21:14:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('15908d2c-d3c2-5bf4-b885-0f2b00164afe', 'Ops automations', 'Runbooks and the scripts behind them.', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'public', '50404c5c-c4e9-5902-8b06-0c61a43b519c', 'open', '2026-11-26T16:00:00+00:00', '2026-11-26T19:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('15908d2c-d3c2-5bf4-b885-0f2b00164afe', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'owner', '2026-11-26T16:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('15908d2c-d3c2-5bf4-b885-0f2b00164afe', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', 'crew', '2026-11-26T16:05:00+00:00', true);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('2b29cd20-8a57-5132-872c-588d15be8471', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'Ops automations', 'public', false, '2026-11-26T16:00:00+00:00', '2026-11-26T16:31:00+00:00', '2026-11-26T16:31:00+00:00', 'claude-opus-5-5', 52, 'keystrokes', 3, '15908d2c-d3c2-5bf4-b885-0f2b00164afe');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('2ee3472e-4f7e-581a-ac40-b5271b2fb286', '2b29cd20-8a57-5132-872c-588d15be8471', 1, 'Draft an on-call runbook for a small SaaS team', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-11-26T16:02:00+00:00', '2026-11-26T16:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('44fc97c3-b95d-5830-bb8e-fd4cf063d169', '2b29cd20-8a57-5132-872c-588d15be8471', 2, 'Add a section on rolling back', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-26T16:11:00+00:00', '2026-11-26T16:12:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('e5472b0b-2baa-5504-bc84-c01775a46278', '2b29cd20-8a57-5132-872c-588d15be8471', 3, 'Who to wake up for what', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-11-26T16:20:00+00:00', '2026-11-26T16:21:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('fd5a2852-9931-5138-8b97-21325e6be34d', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', 'Ops automations', 'public', false, '2026-11-26T16:37:00+00:00', '2026-11-26T16:59:00+00:00', '2026-11-26T16:59:00+00:00', 'claude-opus-5-5', 57, 'keystrokes', 2, '15908d2c-d3c2-5bf4-b885-0f2b00164afe');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('ca78e6b7-c2f2-556a-86ad-810eb41515c3', 'fd5a2852-9931-5138-8b97-21325e6be34d', 1, 'Finish with a short postmortem section', 'Changed it; the rest is untouched.', 'claude-opus-5-5', 'done', '2026-11-26T16:39:00+00:00', '2026-11-26T16:40:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('c1da8eaf-4073-5a6c-9f22-67e8473e23df', 'fd5a2852-9931-5138-8b97-21325e6be34d', 2, 'Make it friendlier, less corporate', 'Changed it; the rest is untouched.', 'claude-opus-5-5', 'done', '2026-11-26T16:48:00+00:00', '2026-11-26T16:49:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('ce813295-56bd-5ed6-87c6-8e4cf78d1226', 'fd5a2852-9931-5138-8b97-21325e6be34d', 'runbook.md', 'markdown', '# On-call Runbook

## When the pager goes off

Acknowledge within five minutes. Open the incident channel and post what you see, even if it is only "looking".

- Check the status dashboard first
- Then the error-rate graph for the last hour
- Then recent deploys

## Rolling back

Every deploy can be rolled back from the deploy screen with one click. When in doubt, roll back first and investigate second.

## Who to wake up

Database: the platform team. Payments: the billing lead. Anything customer-facing for more than 15 minutes: the head of support.

## After it is over

Write a short postmortem within two days: what happened, how we noticed, what we changed. No blame, just learning.
', 693, 3, 2, '2026-11-26T16:49:00+00:00', '2026-11-26T16:49:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('b826ba1c-346d-532a-b053-76149711f28d', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', 'fd5a2852-9931-5138-8b97-21325e6be34d', 'On-call Runbook', 'file', 'runbook.md', 'markdown', '# On-call Runbook

## When the pager goes off

Acknowledge within five minutes. Open the incident channel and post what you see, even if it is only "looking".

- Check the status dashboard first
- Then the error-rate graph for the last hour
- Then recent deploys

## Rolling back

Every deploy can be rolled back from the deploy screen with one click. When in doubt, roll back first and investigate second.

## Who to wake up

Database: the platform team. Payments: the billing lead. Anything customer-facing for more than 15 minutes: the head of support.

## After it is over

Write a short postmortem within two days: what happened, how we noticed, what we changed. No blame, just learning.
', 'public', '2026-11-26T16:51:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('67ba2c60-5d81-5491-843e-1f4b4f355c7f', '2b29cd20-8a57-5132-872c-588d15be8471', '15908d2c-d3c2-5bf4-b885-0f2b00164afe', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', 'Who to wake up for what', true, true, '2026-11-26T16:19:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('0a4d28b8-f496-5918-a7a5-9c06b6f20c70', '67ba2c60-5d81-5491-843e-1f4b4f355c7f', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2b29cd20-8a57-5132-872c-588d15be8471', '2026-11-26T16:20:00+00:00', true, 'e5472b0b-2baa-5504-bc84-c01775a46278', '2026-11-26T16:20:00+00:00');
insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ('15908d2c-d3c2-5bf4-b885-0f2b00164afe', 'e5472b0b-2baa-5504-bc84-c01775a46278', 'This reply missed the keyboard part', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-26T16:22:00+00:00');
insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ('15908d2c-d3c2-5bf4-b885-0f2b00164afe', 'published', 'Runbooks and the scripts behind them.', '2026-11-26T17:05:00+00:00', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-26T17:05:00+00:00', '2026-11-26T17:05:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('7583f49c-fba1-54a9-82cb-e81bb898af61', 'Field guide for new hires', 'Everything a new teammate needs in week one.', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', 'public', 'ac72ca5d-f6b4-5012-ab84-c5eceb448dfd', 'done', '2026-12-04T18:00:00+00:00', '2026-12-04T21:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('7583f49c-fba1-54a9-82cb-e81bb898af61', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', 'owner', '2026-12-04T18:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('7583f49c-fba1-54a9-82cb-e81bb898af61', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'crew', '2026-12-04T18:05:00+00:00', true);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('1932aaa7-d434-5294-af17-b63663a572a1', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', 'Field guide for new hires', 'public', false, '2026-12-04T18:00:00+00:00', '2026-12-04T18:22:00+00:00', '2026-12-04T18:22:00+00:00', 'claude-opus-5-5', 100, 'keystrokes', 2, '7583f49c-fba1-54a9-82cb-e81bb898af61');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('edc3130b-3658-5061-9277-69ac3a759d35', '1932aaa7-d434-5294-af17-b63663a572a1', 1, 'Write a field guide for new hires: week one, how we work, glossary', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-12-04T18:02:00+00:00', '2026-12-04T18:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('aff594b3-a990-59ce-a1c7-5979ed0390f2', '1932aaa7-d434-5294-af17-b63663a572a1', 2, 'Use our words: Voyage, Leg, Vessel, Harbor', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-12-04T18:11:00+00:00', '2026-12-04T18:12:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('b1e5c1b5-972b-5ed4-9d98-423c956ebe83', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'Field guide for new hires', 'public', false, '2026-12-04T18:28:00+00:00', '2026-12-04T18:50:00+00:00', '2026-12-04T18:50:00+00:00', 'claude-opus-5-5', 73, 'keystrokes', 2, '7583f49c-fba1-54a9-82cb-e81bb898af61');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('9d16793d-4529-5f8d-815a-668c94bd6347', 'b1e5c1b5-972b-5ed4-9d98-423c956ebe83', 1, 'Shorter paragraphs please', 'Changed it; the rest is untouched.', 'claude-opus-5-5', 'done', '2026-12-04T18:30:00+00:00', '2026-12-04T18:31:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('11b16a9d-3623-52e9-b19e-b3c9a353fec0', 'b1e5c1b5-972b-5ed4-9d98-423c956ebe83', 2, 'Bullets for how we work', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-12-04T18:39:00+00:00', '2026-12-04T18:40:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('61b5d6ce-b630-528e-810f-2fcb100598a4', 'b1e5c1b5-972b-5ed4-9d98-423c956ebe83', 'field-guide.md', 'markdown', '# New Hire Field Guide

## Week one

Get your laptop, get access, ship one tiny change. The point is to learn the path to production, not the size of the change.

## How we work

We write things down. Decisions live in docs, not in DMs. Meetings end with an owner and a date.

- Default to async
- Demo on Fridays
- Ask in public channels

## Glossary

**Voyage**: a project. **Leg**: one working session. **Vessel**: something we shipped. **Harbor**: a team.
', 460, 5, 2, '2026-12-04T18:40:00+00:00', '2026-12-04T18:40:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('0b8c9ca4-5240-520e-9dfa-a53cbddd0302', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'b1e5c1b5-972b-5ed4-9d98-423c956ebe83', 'New Hire Field Guide', 'file', 'field-guide.md', 'markdown', '# New Hire Field Guide

## Week one

Get your laptop, get access, ship one tiny change. The point is to learn the path to production, not the size of the change.

## How we work

We write things down. Decisions live in docs, not in DMs. Meetings end with an owner and a date.

- Default to async
- Demo on Fridays
- Ask in public channels

## Glossary

**Voyage**: a project. **Leg**: one working session. **Vessel**: something we shipped. **Harbor**: a team.
', 'public', '2026-12-04T18:42:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('88d1ca6d-50eb-5ffc-856e-1f8ffa707d58', 'b1e5c1b5-972b-5ed4-9d98-423c956ebe83', '7583f49c-fba1-54a9-82cb-e81bb898af61', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', 'Shorter paragraphs please', true, true, '2026-12-04T18:29:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('2f74c70e-13ee-5381-901c-253aaf99efcc', '88d1ca6d-50eb-5ffc-856e-1f8ffa707d58', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'b1e5c1b5-972b-5ed4-9d98-423c956ebe83', '2026-12-04T18:30:00+00:00', true, '9d16793d-4529-5f8d-815a-668c94bd6347', '2026-12-04T18:30:00+00:00');
insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ('7583f49c-fba1-54a9-82cb-e81bb898af61', 'published', 'Everything a new teammate needs in week one.', '2026-12-04T18:56:00+00:00', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-12-04T18:56:00+00:00', '2026-12-04T18:56:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('c59b2940-fe12-5910-9b03-d0253b212f5e', 'Arcade night', 'A brick breaker and a dice tray for game night.', '9b367d50-52c5-5e18-8215-df84c2d63a43', 'public', '924f1e09-6919-5a3d-b669-c5075e0d4d4f', 'open', '2026-11-29T14:00:00+00:00', '2026-11-29T17:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('c59b2940-fe12-5910-9b03-d0253b212f5e', '9b367d50-52c5-5e18-8215-df84c2d63a43', 'owner', '2026-11-29T14:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('c59b2940-fe12-5910-9b03-d0253b212f5e', '1372a18c-277f-5074-adb9-b86269fd65dd', 'crew', '2026-11-29T14:05:00+00:00', true);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('6cb65712-db99-5e2a-a05f-622a78327e6f', '9b367d50-52c5-5e18-8215-df84c2d63a43', 'Arcade night', 'public', false, '2026-11-29T14:00:00+00:00', '2026-11-29T14:40:00+00:00', '2026-11-29T14:40:00+00:00', 'claude-opus-5-5', 82, 'keystrokes', 4, 'c59b2940-fe12-5910-9b03-d0253b212f5e');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('bd155d73-ff91-5b36-8478-0d804dad359c', '6cb65712-db99-5e2a-a05f-622a78327e6f', 1, 'Make a brick breaker on a canvas, mouse moves the paddle', 'Changed it; the rest is untouched.', 'claude-opus-5-5', 'done', '2026-11-29T14:02:00+00:00', '2026-11-29T14:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('7ea76e6b-015d-5a1c-88cd-d40bd02e0033', '6cb65712-db99-5e2a-a05f-622a78327e6f', 2, 'Five rows of bricks in rainbow colours', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-29T14:11:00+00:00', '2026-11-29T14:12:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('341fc3c5-fe84-5b05-b660-7835ddc3b0e9', '6cb65712-db99-5e2a-a05f-622a78327e6f', 3, 'Bounce angle depends on where the ball hits the paddle', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-29T14:20:00+00:00', '2026-11-29T14:21:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('ecd7c952-2d95-5305-aa69-bba7833e692a', '6cb65712-db99-5e2a-a05f-622a78327e6f', 4, 'Show a score, lose 30 if you drop the ball', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-29T14:29:00+00:00', '2026-11-29T14:30:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('abe90a13-5576-5e9a-954a-70017b890519', '1372a18c-277f-5074-adb9-b86269fd65dd', 'Arcade night', 'public', false, '2026-11-29T14:46:00+00:00', '2026-11-29T15:08:00+00:00', '2026-11-29T15:08:00+00:00', 'claude-opus-5-5', 51, 'keystrokes', 2, 'c59b2940-fe12-5910-9b03-d0253b212f5e');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('09602249-cda2-5a98-81f4-1fa13d3c3f44', 'abe90a13-5576-5e9a-954a-70017b890519', 1, 'Now a dice tray, shift-click rolls five', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-29T14:48:00+00:00', '2026-11-29T14:49:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('eb114aa1-bb53-5fa5-b96c-2b8b712a1f75', 'abe90a13-5576-5e9a-954a-70017b890519', 2, 'Little pop animation when they land', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-11-29T14:57:00+00:00', '2026-11-29T14:58:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('812dde4a-8e76-5da7-bcc7-9a19249ede18', 'abe90a13-5576-5e9a-954a-70017b890519', 'bricks.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Brick Breaker</title>
<style>
  :root { --accent: #f59e0b; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }

</style>
</head>
<body>
<main>
<h1>Brick Breaker</h1><p class="sub">Move the mouse to steer the paddle.</p><canvas id="c" width="480" height="360" class="card" style="padding:0;width:100%;background:#0b1220"></canvas>
</main>
<script>
const c = document.getElementById(''c''), x = c.getContext(''2d'');
let bx = 240, by = 300, vx = 3, vy = -3, px = 200, score = 0, bricks = [];
for (let r = 0; r < 5; r++) for (let k = 0; k < 9; k++) bricks.push({ x: 12 + k * 52, y: 40 + r * 22, on: true, c: [''#e0533f'', ''#f6c945'', ''#16a34a'', ''#2563eb'', ''#7c3aed''][r] });
c.onmousemove = (e) => { const r = c.getBoundingClientRect(); px = (e.clientX - r.left) * (c.width / r.width) - 40; };
function frame() {
  x.fillStyle = ''#0b1220''; x.fillRect(0, 0, c.width, c.height);
  bricks.forEach((b) => { if (!b.on) return; x.fillStyle = b.c; x.fillRect(b.x, b.y, 46, 16); if (bx > b.x && bx < b.x + 46 && by > b.y && by < b.y + 16) { b.on = false; vy = -vy; score += 10; } });
  bx += vx; by += vy;
  if (bx < 6 || bx > c.width - 6) vx = -vx;
  if (by < 6) vy = -vy;
  if (by > c.height - 28 && bx > px && bx < px + 80) { vy = -Math.abs(vy); vx += (bx - (px + 40)) / 20; }
  if (by > c.height) { bx = 240; by = 300; vy = -3; score = Math.max(0, score - 30); }
  x.fillStyle = ''#fff''; x.fillRect(px, c.height - 22, 80, 8);
  x.beginPath(); x.arc(bx, by, 6, 0, 7); x.fill();
  x.font = ''600 14px system-ui''; x.fillText(''Score '' + score, 12, 22);
  requestAnimationFrame(frame);
}
frame();
</script>
</body>
</html>
', 2622, 3, 1, '2026-11-29T14:49:00+00:00', '2026-11-29T14:49:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('92ec9017-ccdf-5791-aa88-567916cb50e2', '1372a18c-277f-5074-adb9-b86269fd65dd', 'abe90a13-5576-5e9a-954a-70017b890519', 'Brick Breaker', 'file', 'bricks.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Brick Breaker</title>
<style>
  :root { --accent: #f59e0b; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }

</style>
</head>
<body>
<main>
<h1>Brick Breaker</h1><p class="sub">Move the mouse to steer the paddle.</p><canvas id="c" width="480" height="360" class="card" style="padding:0;width:100%;background:#0b1220"></canvas>
</main>
<script>
const c = document.getElementById(''c''), x = c.getContext(''2d'');
let bx = 240, by = 300, vx = 3, vy = -3, px = 200, score = 0, bricks = [];
for (let r = 0; r < 5; r++) for (let k = 0; k < 9; k++) bricks.push({ x: 12 + k * 52, y: 40 + r * 22, on: true, c: [''#e0533f'', ''#f6c945'', ''#16a34a'', ''#2563eb'', ''#7c3aed''][r] });
c.onmousemove = (e) => { const r = c.getBoundingClientRect(); px = (e.clientX - r.left) * (c.width / r.width) - 40; };
function frame() {
  x.fillStyle = ''#0b1220''; x.fillRect(0, 0, c.width, c.height);
  bricks.forEach((b) => { if (!b.on) return; x.fillStyle = b.c; x.fillRect(b.x, b.y, 46, 16); if (bx > b.x && bx < b.x + 46 && by > b.y && by < b.y + 16) { b.on = false; vy = -vy; score += 10; } });
  bx += vx; by += vy;
  if (bx < 6 || bx > c.width - 6) vx = -vx;
  if (by < 6) vy = -vy;
  if (by > c.height - 28 && bx > px && bx < px + 80) { vy = -Math.abs(vy); vx += (bx - (px + 40)) / 20; }
  if (by > c.height) { bx = 240; by = 300; vy = -3; score = Math.max(0, score - 30); }
  x.fillStyle = ''#fff''; x.fillRect(px, c.height - 22, 80, 8);
  x.beginPath(); x.arc(bx, by, 6, 0, 7); x.fill();
  x.font = ''600 14px system-ui''; x.fillText(''Score '' + score, 12, 22);
  requestAnimationFrame(frame);
}
frame();
</script>
</body>
</html>
', 'public', '2026-11-29T14:51:00+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('65b2bbe7-b3af-5a52-a0ed-f6bb2c865c4c', 'abe90a13-5576-5e9a-954a-70017b890519', 'dice.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Dice Tray</title>
<style>
  :root { --accent: #7c3aed; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .dice { display: flex; gap: 10px; min-height: 72px; margin-bottom: 16px; } .die { width: 64px; height: 64px; border-radius: 14px; background: var(--accent); color: #fff; display: grid; place-items: center; font-size: 30px; font-weight: 800; animation: pop .3s; } @keyframes pop { from { transform: rotate(-20deg) scale(.6); } }
</style>
</head>
<body>
<main>
<h1>Dice Tray</h1><p class="sub">Click to roll. Shift-click to roll five.</p><div class="card"><div id="d" class="dice"></div><button id="r">Roll</button></div>
</main>
<script>
const F=''⚀⚁⚂⚃⚄⚅'';document.getElementById(''r'').onclick=e=>{const n=e.shiftKey?5:2,d=document.getElementById(''d'');d.innerHTML='''';for(let i=0;i<n;i++){const x=document.createElement(''div'');x.className=''die'';x.textContent=F[Math.random()*6|0];d.append(x)}};
</script>
</body>
</html>
', 1959, 4, 2, '2026-11-29T14:58:00+00:00', '2026-11-29T14:58:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('992a0328-5c5b-5978-ab2e-a0b7828869dd', '1372a18c-277f-5074-adb9-b86269fd65dd', 'abe90a13-5576-5e9a-954a-70017b890519', 'Dice Tray', 'file', 'dice.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Dice Tray</title>
<style>
  :root { --accent: #7c3aed; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .dice { display: flex; gap: 10px; min-height: 72px; margin-bottom: 16px; } .die { width: 64px; height: 64px; border-radius: 14px; background: var(--accent); color: #fff; display: grid; place-items: center; font-size: 30px; font-weight: 800; animation: pop .3s; } @keyframes pop { from { transform: rotate(-20deg) scale(.6); } }
</style>
</head>
<body>
<main>
<h1>Dice Tray</h1><p class="sub">Click to roll. Shift-click to roll five.</p><div class="card"><div id="d" class="dice"></div><button id="r">Roll</button></div>
</main>
<script>
const F=''⚀⚁⚂⚃⚄⚅'';document.getElementById(''r'').onclick=e=>{const n=e.shiftKey?5:2,d=document.getElementById(''d'');d.innerHTML='''';for(let i=0;i<n;i++){const x=document.createElement(''div'');x.className=''die'';x.textContent=F[Math.random()*6|0];d.append(x)}};
</script>
</body>
</html>
', 'public', '2026-11-29T15:00:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('e8bd9735-1d9c-5a4f-a0eb-1ff4baabe84b', '6cb65712-db99-5e2a-a05f-622a78327e6f', 'c59b2940-fe12-5910-9b03-d0253b212f5e', '1372a18c-277f-5074-adb9-b86269fd65dd', 'Show a score, lose 30 if you drop the ball', true, true, '2026-11-29T14:28:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('396d04ac-5e75-59d9-8897-b2feb8984e04', 'e8bd9735-1d9c-5a4f-a0eb-1ff4baabe84b', '1372a18c-277f-5074-adb9-b86269fd65dd', '9b367d50-52c5-5e18-8215-df84c2d63a43', '6cb65712-db99-5e2a-a05f-622a78327e6f', '2026-11-29T14:29:00+00:00', true, 'ecd7c952-2d95-5305-aa69-bba7833e692a', '2026-11-29T14:29:00+00:00');
insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ('c59b2940-fe12-5910-9b03-d0253b212f5e', '341fc3c5-fe84-5b05-b660-7835ddc3b0e9', 'This reply missed the keyboard part', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-29T14:22:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('92441730-110d-50b4-a4b1-25eaff0df7d9', 'Money tools', 'Loans and splitting the bill.', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', 'public', 'ac72ca5d-f6b4-5012-ab84-c5eceb448dfd', 'open', '2026-12-05T14:00:00+00:00', '2026-12-05T17:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('92441730-110d-50b4-a4b1-25eaff0df7d9', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', 'owner', '2026-12-05T14:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('92441730-110d-50b4-a4b1-25eaff0df7d9', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', 'crew', '2026-12-05T14:05:00+00:00', true);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('2a454bc2-d127-552f-b986-b2f618563592', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', 'Money tools', 'public', false, '2026-12-05T14:00:00+00:00', '2026-12-05T14:31:00+00:00', '2026-12-05T14:31:00+00:00', 'claude-opus-5-5', 54, 'keystrokes', 3, '92441730-110d-50b4-a4b1-25eaff0df7d9');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('43e1e506-ebe3-5e60-af1d-b034372d5ed6', '2a454bc2-d127-552f-b986-b2f618563592', 1, 'Build a loan calculator: amount, rate, years', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-12-05T14:02:00+00:00', '2026-12-05T14:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('7c072c6f-90ab-5950-a063-a859d5a7de5d', '2a454bc2-d127-552f-b986-b2f618563592', 2, 'Show the monthly payment big', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-12-05T14:11:00+00:00', '2026-12-05T14:12:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('db23b21d-1dbc-57a3-9783-6b07c1838e87', '2a454bc2-d127-552f-b986-b2f618563592', 3, 'Add a year by year schedule table', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-12-05T14:20:00+00:00', '2026-12-05T14:21:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('137acbb8-3655-5bf8-9518-980d3db664bc', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', 'Money tools', 'public', false, '2026-12-05T14:37:00+00:00', '2026-12-05T14:59:00+00:00', '2026-12-05T14:59:00+00:00', 'claude-opus-5-5', 89, 'keystrokes', 2, '92441730-110d-50b4-a4b1-25eaff0df7d9');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('745629e1-192e-5b0f-b278-8744ee12142e', '137acbb8-3655-5bf8-9518-980d3db664bc', 1, 'Total interest under the payment', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-12-05T14:39:00+00:00', '2026-12-05T14:40:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('179f5f04-fcd8-51f7-85b0-eac87c149949', '137acbb8-3655-5bf8-9518-980d3db664bc', 2, 'Now the smallest possible tip splitter', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-12-05T14:48:00+00:00', '2026-12-05T14:49:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('617aff48-c796-5525-82e7-76d7e0180f37', '137acbb8-3655-5bf8-9518-980d3db664bc', 'loan.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Loan Planner</title>
<style>
  :root { --accent: #4f46e5; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; }
  .big { font-size: 34px; font-weight: 800; color: var(--accent); margin: 18px 0 0; }
  table { width: 100%; border-collapse: collapse; font-variant-numeric: tabular-nums; font-size: 14px; }
  th, td { text-align: right; padding: 6px 8px; border-bottom: 1px solid #eef2f5; } th:first-child, td:first-child { text-align: left; }
</style>
</head>
<body>
<main>
<h1>Loan Planner</h1><p class="sub">Monthly payment and the year-by-year schedule.</p>
<div class="card"><div class="grid"><label>Amount<input id="p" type="number" value="420000"></label><label>Rate %<input id="r" type="number" value="6.4" step=".1"></label><label>Years<input id="y" type="number" value="30"></label></div>
<p id="m" class="big"></p><p id="i" class="sub"></p>
<table><thead><tr><th>Year</th><th>Principal</th><th>Interest</th><th>Balance</th></tr></thead><tbody id="t"></tbody></table></div>
</main>
<script>
const $ = (id) => document.getElementById(id);
function go() {
  const P = +$(''p'').value, r = +$(''r'').value / 1200, n = +$(''y'').value * 12;
  const m = r ? P * r / (1 - Math.pow(1 + r, -n)) : P / n;
  $(''m'').textContent = ''$'' + m.toFixed(0).replace(/\B(?=(\d{3})+(?!\d))/g, '','') + '' / month'';
  $(''i'').textContent = ''Total interest: $'' + (m * n - P).toFixed(0).replace(/\B(?=(\d{3})+(?!\d))/g, '','');
  const rows = []; let bal = P;
  for (let yr = 1; yr <= n / 12; yr++) {
    let int = 0, pr = 0;
    for (let k = 0; k < 12; k++) { const ii = bal * r; int += ii; pr += m - ii; bal -= m - ii; }
    rows.push(`<tr><td>${yr}</td><td>$${pr.toFixed(0)}</td><td>$${int.toFixed(0)}</td><td>$${Math.max(0, bal).toFixed(0)}</td></tr>`);
  }
  $(''t'').innerHTML = rows.join('''');
}
document.querySelectorAll(''input'').forEach((x) => x.oninput = go); go();
</script>
</body>
</html>
', 2964, 4, 1, '2026-12-05T14:40:00+00:00', '2026-12-05T14:40:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('62aa6d3f-57ad-5dfa-9808-9e6215dd52ba', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '137acbb8-3655-5bf8-9518-980d3db664bc', 'Loan Planner', 'file', 'loan.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Loan Planner</title>
<style>
  :root { --accent: #4f46e5; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; }
  .big { font-size: 34px; font-weight: 800; color: var(--accent); margin: 18px 0 0; }
  table { width: 100%; border-collapse: collapse; font-variant-numeric: tabular-nums; font-size: 14px; }
  th, td { text-align: right; padding: 6px 8px; border-bottom: 1px solid #eef2f5; } th:first-child, td:first-child { text-align: left; }
</style>
</head>
<body>
<main>
<h1>Loan Planner</h1><p class="sub">Monthly payment and the year-by-year schedule.</p>
<div class="card"><div class="grid"><label>Amount<input id="p" type="number" value="420000"></label><label>Rate %<input id="r" type="number" value="6.4" step=".1"></label><label>Years<input id="y" type="number" value="30"></label></div>
<p id="m" class="big"></p><p id="i" class="sub"></p>
<table><thead><tr><th>Year</th><th>Principal</th><th>Interest</th><th>Balance</th></tr></thead><tbody id="t"></tbody></table></div>
</main>
<script>
const $ = (id) => document.getElementById(id);
function go() {
  const P = +$(''p'').value, r = +$(''r'').value / 1200, n = +$(''y'').value * 12;
  const m = r ? P * r / (1 - Math.pow(1 + r, -n)) : P / n;
  $(''m'').textContent = ''$'' + m.toFixed(0).replace(/\B(?=(\d{3})+(?!\d))/g, '','') + '' / month'';
  $(''i'').textContent = ''Total interest: $'' + (m * n - P).toFixed(0).replace(/\B(?=(\d{3})+(?!\d))/g, '','');
  const rows = []; let bal = P;
  for (let yr = 1; yr <= n / 12; yr++) {
    let int = 0, pr = 0;
    for (let k = 0; k < 12; k++) { const ii = bal * r; int += ii; pr += m - ii; bal -= m - ii; }
    rows.push(`<tr><td>${yr}</td><td>$${pr.toFixed(0)}</td><td>$${int.toFixed(0)}</td><td>$${Math.max(0, bal).toFixed(0)}</td></tr>`);
  }
  $(''t'').innerHTML = rows.join('''');
}
document.querySelectorAll(''input'').forEach((x) => x.oninput = go); go();
</script>
</body>
</html>
', 'public', '2026-12-05T14:42:00+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('e0c9c1bc-7300-5535-acb8-098aff2095d9', '137acbb8-3655-5bf8-9518-980d3db664bc', 'tip.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tip Splitter</title>
<style>
  :root { --accent: #0e9f6e; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .grid { display: grid; gap: 14px; } .out { font-size: 28px; font-weight: 800; color: var(--accent); }
</style>
</head>
<body>
<main>
<h1>Tip Splitter</h1><p class="sub">Dinner math, done.</p>
<div class="card grid"><label>Bill<input id="b" type="number" value="84"></label><label>Tip %<input id="t" type="number" value="20"></label><label>People<input id="p" type="number" value="3"></label><div class="out" id="o"></div></div>
</main>
<script>
const $=id=>document.getElementById(id);function go(){const b=+$(''b'').value,t=+$(''t'').value,p=Math.max(1,+$(''p'').value);$(''o'').textContent=''$''+(b*(1+t/100)/p).toFixed(2)+'' each''}document.querySelectorAll(''input'').forEach(i=>i.oninput=go);go();
</script>
</body>
</html>
', 1848, 4, 2, '2026-12-05T14:49:00+00:00', '2026-12-05T14:49:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('d9cf3d4f-ea8d-5377-9acb-d823d89304c6', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '137acbb8-3655-5bf8-9518-980d3db664bc', 'Tip Splitter', 'file', 'tip.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tip Splitter</title>
<style>
  :root { --accent: #0e9f6e; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .grid { display: grid; gap: 14px; } .out { font-size: 28px; font-weight: 800; color: var(--accent); }
</style>
</head>
<body>
<main>
<h1>Tip Splitter</h1><p class="sub">Dinner math, done.</p>
<div class="card grid"><label>Bill<input id="b" type="number" value="84"></label><label>Tip %<input id="t" type="number" value="20"></label><label>People<input id="p" type="number" value="3"></label><div class="out" id="o"></div></div>
</main>
<script>
const $=id=>document.getElementById(id);function go(){const b=+$(''b'').value,t=+$(''t'').value,p=Math.max(1,+$(''p'').value);$(''o'').textContent=''$''+(b*(1+t/100)/p).toFixed(2)+'' each''}document.querySelectorAll(''input'').forEach(i=>i.oninput=go);go();
</script>
</body>
</html>
', 'public', '2026-12-05T14:51:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('28d1b6c2-9d09-571f-b705-64edc5ed6d24', '2a454bc2-d127-552f-b986-b2f618563592', '92441730-110d-50b4-a4b1-25eaff0df7d9', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', 'Add a year by year schedule table', true, true, '2026-12-05T14:19:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('5f387def-3d96-578e-a338-cb6ea50b3ec0', '28d1b6c2-9d09-571f-b705-64edc5ed6d24', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2a454bc2-d127-552f-b986-b2f618563592', '2026-12-05T14:20:00+00:00', true, 'db23b21d-1dbc-57a3-9783-6b07c1838e87', '2026-12-05T14:20:00+00:00');
insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ('92441730-110d-50b4-a4b1-25eaff0df7d9', 'db23b21d-1dbc-57a3-9783-6b07c1838e87', 'This reply missed the keyboard part', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-12-05T14:22:00+00:00');
insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ('92441730-110d-50b4-a4b1-25eaff0df7d9', 'published', 'Loans and splitting the bill.', '2026-12-05T15:05:00+00:00', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-12-05T15:05:00+00:00', '2026-12-05T15:05:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('433a9562-7e5c-5c9b-9578-db5eb90cbdd3', 'Gulf fleet registry', 'Every vessel on the Gulf, searchable and sortable.', '9ae68257-0826-5d18-8ef5-bcecb81121ab', 'public', '50404c5c-c4e9-5902-8b06-0c61a43b519c', 'done', '2026-11-28T12:00:00+00:00', '2026-11-28T15:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('433a9562-7e5c-5c9b-9578-db5eb90cbdd3', '9ae68257-0826-5d18-8ef5-bcecb81121ab', 'owner', '2026-11-28T12:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('433a9562-7e5c-5c9b-9578-db5eb90cbdd3', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', 'crew', '2026-11-28T12:05:00+00:00', true);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('433a9562-7e5c-5c9b-9578-db5eb90cbdd3', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'crew', '2026-11-28T12:05:00+00:00', false);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('b224f19c-8c21-5760-81ac-1d47cfc1f50d', '9ae68257-0826-5d18-8ef5-bcecb81121ab', 'Gulf fleet registry', 'public', false, '2026-11-28T12:00:00+00:00', '2026-11-28T12:31:00+00:00', '2026-11-28T12:31:00+00:00', 'claude-opus-5-5', 71, 'keystrokes', 3, '433a9562-7e5c-5c9b-9578-db5eb90cbdd3');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('006708b4-d5c8-52ce-ac22-caa8e4d40b0e', 'b224f19c-8c21-5760-81ac-1d47cfc1f50d', 1, 'Make a registry page of Gulf coast vessels: name, type, home port, year built, length', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-11-28T12:02:00+00:00', '2026-11-28T12:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('119556e0-6ed2-5391-9674-968cc3e03f22', 'b224f19c-8c21-5760-81ac-1d47cfc1f50d', 2, 'Generate a couple thousand realistic rows', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-28T12:11:00+00:00', '2026-11-28T12:12:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('a794e2d5-f57d-52af-94dc-1a871059bcb1', 'b224f19c-8c21-5760-81ac-1d47cfc1f50d', 3, 'Search box across every column', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-11-28T12:20:00+00:00', '2026-11-28T12:21:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('f81a137d-73a9-52e9-9432-9a4c42184016', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', 'Gulf fleet registry', 'public', false, '2026-11-28T12:37:00+00:00', '2026-11-28T12:59:00+00:00', '2026-11-28T12:59:00+00:00', 'claude-opus-5-5', 51, 'keystrokes', 2, '433a9562-7e5c-5c9b-9578-db5eb90cbdd3');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('21ce16e8-8092-5da3-ae99-7b6ea8a4bb57', 'f81a137d-73a9-52e9-9432-9a4c42184016', 1, 'Click a header to sort, click again to flip', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-28T12:39:00+00:00', '2026-11-28T12:40:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('e2954dd4-b5ce-5889-9663-0cd0d607970d', 'f81a137d-73a9-52e9-9432-9a4c42184016', 2, 'Sticky navy header', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-28T12:48:00+00:00', '2026-11-28T12:49:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('fc06fca7-6776-5a48-93bf-d4a768e22f5b', 'f81a137d-73a9-52e9-9432-9a4c42184016', 'registry.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Gulf Fleet Registry</title>
<style>
  :root { --accent: #1e3a8a; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  table { width: 100%; border-collapse: collapse; }
  th, td { padding: 8px 14px; text-align: left; border-bottom: 1px solid #edf1f4; }
  thead th { position: sticky; top: 0; background: var(--accent); color: #fff; cursor: pointer; }
</style>
</head>
<body>
<main>
<h1>Gulf Fleet Registry</h1>
<p class="sub">Every vessel homeported on the Gulf, searchable. Click a header to sort.</p>
<input id="f" placeholder="Search by name, type or port" style="margin-bottom:16px">
<div class="card" style="padding:0;overflow:hidden">
  <table id="t">
    <thead><tr><th data-k="0">Name</th><th data-k="1">Type</th><th data-k="2">Home port</th><th data-k="3">Built</th><th data-k="4">Length</th></tr></thead>
    <tbody>
      <tr><td>Albatross 1</td><td>Tug</td><td>Galveston</td><td>1958</td><td>40 ft</td></tr>
      <tr><td>Bluefin 1</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>77 ft</td></tr>
      <tr><td>Cormorant 1</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>114 ft</td></tr>
      <tr><td>Dauntless 1</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>151 ft</td></tr>
      <tr><td>Ember 1</td><td>Barge</td><td>Tampa</td><td>2010</td><td>188 ft</td></tr>
      <tr><td>Fathom 1</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>225 ft</td></tr>
      <tr><td>Gale 1</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>262 ft</td></tr>
      <tr><td>Halyard 1</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>299 ft</td></tr>
      <tr><td>Ironside 1</td><td>Tug</td><td>Galveston</td><td>1996</td><td>336 ft</td></tr>
      <tr><td>Juniper 1</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>373 ft</td></tr>
      <tr><td>Kestrel 1</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>410 ft</td></tr>
      <tr><td>Lodestar 1</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>447 ft</td></tr>
      <tr><td>Mistral 1</td><td>Barge</td><td>Tampa</td><td>1982</td><td>484 ft</td></tr>
      <tr><td>Nautilus 1</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>521 ft</td></tr>
      <tr><td>Osprey 1</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>558 ft</td></tr>
      <tr><td>Pelican 1</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>595 ft</td></tr>
      <tr><td>Quarterdeck 1</td><td>Tug</td><td>Galveston</td><td>1968</td><td>632 ft</td></tr>
      <tr><td>Riptide 1</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>669 ft</td></tr>
      <tr><td>Sextant 1</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>706 ft</td></tr>
      <tr><td>Tern 1</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>743 ft</td></tr>
      <tr><td>Albatross 2</td><td>Barge</td><td>Tampa</td><td>2020</td><td>780 ft</td></tr>
      <tr><td>Bluefin 2</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>817 ft</td></tr>
      <tr><td>Cormorant 2</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>854 ft</td></tr>
      <tr><td>Dauntless 2</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>891 ft</td></tr>
      <tr><td>Ember 2</td><td>Tug</td><td>Galveston</td><td>2006</td><td>928 ft</td></tr>
      <tr><td>Fathom 2</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>65 ft</td></tr>
      <tr><td>Gale 2</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>102 ft</td></tr>
      <tr><td>Halyard 2</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>139 ft</td></tr>
      <tr><td>Ironside 2</td><td>Barge</td><td>Tampa</td><td>1992</td><td>176 ft</td></tr>
      <tr><td>Juniper 2</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>213 ft</td></tr>
      <tr><td>Kestrel 2</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>250 ft</td></tr>
      <tr><td>Lodestar 2</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>287 ft</td></tr>
      <tr><td>Mistral 2</td><td>Tug</td><td>Galveston</td><td>1978</td><td>324 ft</td></tr>
      <tr><td>Nautilus 2</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>361 ft</td></tr>
      <tr><td>Osprey 2</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>398 ft</td></tr>
      <tr><td>Pelican 2</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>435 ft</td></tr>
      <tr><td>Quarterdeck 2</td><td>Barge</td><td>Tampa</td><td>1964</td><td>472 ft</td></tr>
      <tr><td>Riptide 2</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>509 ft</td></tr>
      <tr><td>Sextant 2</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>546 ft</td></tr>
      <tr><td>Tern 2</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>583 ft</td></tr>
      <tr><td>Albatross 3</td><td>Tug</td><td>Galveston</td><td>2016</td><td>620 ft</td></tr>
      <tr><td>Bluefin 3</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>657 ft</td></tr>
      <tr><td>Cormorant 3</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>694 ft</td></tr>
      <tr><td>Dauntless 3</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>731 ft</td></tr>
      <tr><td>Ember 3</td><td>Barge</td><td>Tampa</td><td>2002</td><td>768 ft</td></tr>
      <tr><td>Fathom 3</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>805 ft</td></tr>
      <tr><td>Gale 3</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>842 ft</td></tr>
      <tr><td>Halyard 3</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>879 ft</td></tr>
      <tr><td>Ironside 3</td><td>Tug</td><td>Galveston</td><td>1988</td><td>916 ft</td></tr>
      <tr><td>Juniper 3</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>53 ft</td></tr>
      <tr><td>Kestrel 3</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>90 ft</td></tr>
      <tr><td>Lodestar 3</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>127 ft</td></tr>
      <tr><td>Mistral 3</td><td>Barge</td><td>Tampa</td><td>1974</td><td>164 ft</td></tr>
      <tr><td>Nautilus 3</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>201 ft</td></tr>
      <tr><td>Osprey 3</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>238 ft</td></tr>
      <tr><td>Pelican 3</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>275 ft</td></tr>
      <tr><td>Quarterdeck 3</td><td>Tug</td><td>Galveston</td><td>1960</td><td>312 ft</td></tr>
      <tr><td>Riptide 3</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>349 ft</td></tr>
      <tr><td>Sextant 3</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>386 ft</td></tr>
      <tr><td>Tern 3</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>423 ft</td></tr>
      <tr><td>Albatross 4</td><td>Barge</td><td>Tampa</td><td>2012</td><td>460 ft</td></tr>
      <tr><td>Bluefin 4</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>497 ft</td></tr>
      <tr><td>Cormorant 4</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>534 ft</td></tr>
      <tr><td>Dauntless 4</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>571 ft</td></tr>
      <tr><td>Ember 4</td><td>Tug</td><td>Galveston</td><td>1998</td><td>608 ft</td></tr>
      <tr><td>Fathom 4</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>645 ft</td></tr>
      <tr><td>Gale 4</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>682 ft</td></tr>
      <tr><td>Halyard 4</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>719 ft</td></tr>
      <tr><td>Ironside 4</td><td>Barge</td><td>Tampa</td><td>1984</td><td>756 ft</td></tr>
      <tr><td>Juniper 4</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>793 ft</td></tr>
      <tr><td>Kestrel 4</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>830 ft</td></tr>
      <tr><td>Lodestar 4</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>867 ft</td></tr>
      <tr><td>Mistral 4</td><td>Tug</td><td>Galveston</td><td>1970</td><td>904 ft</td></tr>
      <tr><td>Nautilus 4</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>41 ft</td></tr>
      <tr><td>Osprey 4</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>78 ft</td></tr>
      <tr><td>Pelican 4</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>115 ft</td></tr>
      <tr><td>Quarterdeck 4</td><td>Barge</td><td>Tampa</td><td>2022</td><td>152 ft</td></tr>
      <tr><td>Riptide 4</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>189 ft</td></tr>
      <tr><td>Sextant 4</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>226 ft</td></tr>
      <tr><td>Tern 4</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>263 ft</td></tr>
      <tr><td>Albatross 5</td><td>Tug</td><td>Galveston</td><td>2008</td><td>300 ft</td></tr>
      <tr><td>Bluefin 5</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>337 ft</td></tr>
      <tr><td>Cormorant 5</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>374 ft</td></tr>
      <tr><td>Dauntless 5</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>411 ft</td></tr>
      <tr><td>Ember 5</td><td>Barge</td><td>Tampa</td><td>1994</td><td>448 ft</td></tr>
      <tr><td>Fathom 5</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>485 ft</td></tr>
      <tr><td>Gale 5</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>522 ft</td></tr>
      <tr><td>Halyard 5</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>559 ft</td></tr>
      <tr><td>Ironside 5</td><td>Tug</td><td>Galveston</td><td>1980</td><td>596 ft</td></tr>
      <tr><td>Juniper 5</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>633 ft</td></tr>
      <tr><td>Kestrel 5</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>670 ft</td></tr>
      <tr><td>Lodestar 5</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>707 ft</td></tr>
      <tr><td>Mistral 5</td><td>Barge</td><td>Tampa</td><td>1966</td><td>744 ft</td></tr>
      <tr><td>Nautilus 5</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>781 ft</td></tr>
      <tr><td>Osprey 5</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>818 ft</td></tr>
      <tr><td>Pelican 5</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>855 ft</td></tr>
      <tr><td>Quarterdeck 5</td><td>Tug</td><td>Galveston</td><td>2018</td><td>892 ft</td></tr>
      <tr><td>Riptide 5</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>929 ft</td></tr>
      <tr><td>Sextant 5</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>66 ft</td></tr>
      <tr><td>Tern 5</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>103 ft</td></tr>
      <tr><td>Albatross 6</td><td>Barge</td><td>Tampa</td><td>2004</td><td>140 ft</td></tr>
      <tr><td>Bluefin 6</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>177 ft</td></tr>
      <tr><td>Cormorant 6</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>214 ft</td></tr>
      <tr><td>Dauntless 6</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>251 ft</td></tr>
      <tr><td>Ember 6</td><td>Tug</td><td>Galveston</td><td>1990</td><td>288 ft</td></tr>
      <tr><td>Fathom 6</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>325 ft</td></tr>
      <tr><td>Gale 6</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>362 ft</td></tr>
      <tr><td>Halyard 6</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>399 ft</td></tr>
      <tr><td>Ironside 6</td><td>Barge</td><td>Tampa</td><td>1976</td><td>436 ft</td></tr>
      <tr><td>Juniper 6</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>473 ft</td></tr>
      <tr><td>Kestrel 6</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>510 ft</td></tr>
      <tr><td>Lodestar 6</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>547 ft</td></tr>
      <tr><td>Mistral 6</td><td>Tug</td><td>Galveston</td><td>1962</td><td>584 ft</td></tr>
      <tr><td>Nautilus 6</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>621 ft</td></tr>
      <tr><td>Osprey 6</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>658 ft</td></tr>
      <tr><td>Pelican 6</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>695 ft</td></tr>
      <tr><td>Quarterdeck 6</td><td>Barge</td><td>Tampa</td><td>2014</td><td>732 ft</td></tr>
      <tr><td>Riptide 6</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>769 ft</td></tr>
      <tr><td>Sextant 6</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>806 ft</td></tr>
      <tr><td>Tern 6</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>843 ft</td></tr>
      <tr><td>Albatross 7</td><td>Tug</td><td>Galveston</td><td>2000</td><td>880 ft</td></tr>
      <tr><td>Bluefin 7</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>917 ft</td></tr>
      <tr><td>Cormorant 7</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>54 ft</td></tr>
      <tr><td>Dauntless 7</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>91 ft</td></tr>
      <tr><td>Ember 7</td><td>Barge</td><td>Tampa</td><td>1986</td><td>128 ft</td></tr>
      <tr><td>Fathom 7</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>165 ft</td></tr>
      <tr><td>Gale 7</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>202 ft</td></tr>
      <tr><td>Halyard 7</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>239 ft</td></tr>
      <tr><td>Ironside 7</td><td>Tug</td><td>Galveston</td><td>1972</td><td>276 ft</td></tr>
      <tr><td>Juniper 7</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>313 ft</td></tr>
      <tr><td>Kestrel 7</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>350 ft</td></tr>
      <tr><td>Lodestar 7</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>387 ft</td></tr>
      <tr><td>Mistral 7</td><td>Barge</td><td>Tampa</td><td>1958</td><td>424 ft</td></tr>
      <tr><td>Nautilus 7</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>461 ft</td></tr>
      <tr><td>Osprey 7</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>498 ft</td></tr>
      <tr><td>Pelican 7</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>535 ft</td></tr>
      <tr><td>Quarterdeck 7</td><td>Tug</td><td>Galveston</td><td>2010</td><td>572 ft</td></tr>
      <tr><td>Riptide 7</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>609 ft</td></tr>
      <tr><td>Sextant 7</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>646 ft</td></tr>
      <tr><td>Tern 7</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>683 ft</td></tr>
      <tr><td>Albatross 8</td><td>Barge</td><td>Tampa</td><td>1996</td><td>720 ft</td></tr>
      <tr><td>Bluefin 8</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>757 ft</td></tr>
      <tr><td>Cormorant 8</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>794 ft</td></tr>
      <tr><td>Dauntless 8</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>831 ft</td></tr>
      <tr><td>Ember 8</td><td>Tug</td><td>Galveston</td><td>1982</td><td>868 ft</td></tr>
      <tr><td>Fathom 8</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>905 ft</td></tr>
      <tr><td>Gale 8</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>42 ft</td></tr>
      <tr><td>Halyard 8</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>79 ft</td></tr>
      <tr><td>Ironside 8</td><td>Barge</td><td>Tampa</td><td>1968</td><td>116 ft</td></tr>
      <tr><td>Juniper 8</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>153 ft</td></tr>
      <tr><td>Kestrel 8</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>190 ft</td></tr>
      <tr><td>Lodestar 8</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>227 ft</td></tr>
      <tr><td>Mistral 8</td><td>Tug</td><td>Galveston</td><td>2020</td><td>264 ft</td></tr>
      <tr><td>Nautilus 8</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>301 ft</td></tr>
      <tr><td>Osprey 8</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>338 ft</td></tr>
      <tr><td>Pelican 8</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>375 ft</td></tr>
      <tr><td>Quarterdeck 8</td><td>Barge</td><td>Tampa</td><td>2006</td><td>412 ft</td></tr>
      <tr><td>Riptide 8</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>449 ft</td></tr>
      <tr><td>Sextant 8</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>486 ft</td></tr>
      <tr><td>Tern 8</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>523 ft</td></tr>
      <tr><td>Albatross 9</td><td>Tug</td><td>Galveston</td><td>1992</td><td>560 ft</td></tr>
      <tr><td>Bluefin 9</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>597 ft</td></tr>
      <tr><td>Cormorant 9</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>634 ft</td></tr>
      <tr><td>Dauntless 9</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>671 ft</td></tr>
      <tr><td>Ember 9</td><td>Barge</td><td>Tampa</td><td>1978</td><td>708 ft</td></tr>
      <tr><td>Fathom 9</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>745 ft</td></tr>
      <tr><td>Gale 9</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>782 ft</td></tr>
      <tr><td>Halyard 9</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>819 ft</td></tr>
      <tr><td>Ironside 9</td><td>Tug</td><td>Galveston</td><td>1964</td><td>856 ft</td></tr>
      <tr><td>Juniper 9</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>893 ft</td></tr>
      <tr><td>Kestrel 9</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>930 ft</td></tr>
      <tr><td>Lodestar 9</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>67 ft</td></tr>
      <tr><td>Mistral 9</td><td>Barge</td><td>Tampa</td><td>2016</td><td>104 ft</td></tr>
      <tr><td>Nautilus 9</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>141 ft</td></tr>
      <tr><td>Osprey 9</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>178 ft</td></tr>
      <tr><td>Pelican 9</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>215 ft</td></tr>
      <tr><td>Quarterdeck 9</td><td>Tug</td><td>Galveston</td><td>2002</td><td>252 ft</td></tr>
      <tr><td>Riptide 9</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>289 ft</td></tr>
      <tr><td>Sextant 9</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>326 ft</td></tr>
      <tr><td>Tern 9</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>363 ft</td></tr>
      <tr><td>Albatross 10</td><td>Barge</td><td>Tampa</td><td>1988</td><td>400 ft</td></tr>
      <tr><td>Bluefin 10</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>437 ft</td></tr>
      <tr><td>Cormorant 10</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>474 ft</td></tr>
      <tr><td>Dauntless 10</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>511 ft</td></tr>
      <tr><td>Ember 10</td><td>Tug</td><td>Galveston</td><td>1974</td><td>548 ft</td></tr>
      <tr><td>Fathom 10</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>585 ft</td></tr>
      <tr><td>Gale 10</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>622 ft</td></tr>
      <tr><td>Halyard 10</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>659 ft</td></tr>
      <tr><td>Ironside 10</td><td>Barge</td><td>Tampa</td><td>1960</td><td>696 ft</td></tr>
      <tr><td>Juniper 10</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>733 ft</td></tr>
      <tr><td>Kestrel 10</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>770 ft</td></tr>
      <tr><td>Lodestar 10</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>807 ft</td></tr>
      <tr><td>Mistral 10</td><td>Tug</td><td>Galveston</td><td>2012</td><td>844 ft</td></tr>
      <tr><td>Nautilus 10</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>881 ft</td></tr>
      <tr><td>Osprey 10</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>918 ft</td></tr>
      <tr><td>Pelican 10</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>55 ft</td></tr>
      <tr><td>Quarterdeck 10</td><td>Barge</td><td>Tampa</td><td>1998</td><td>92 ft</td></tr>
      <tr><td>Riptide 10</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>129 ft</td></tr>
      <tr><td>Sextant 10</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>166 ft</td></tr>
      <tr><td>Tern 10</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>203 ft</td></tr>
      <tr><td>Albatross 11</td><td>Tug</td><td>Galveston</td><td>1984</td><td>240 ft</td></tr>
      <tr><td>Bluefin 11</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>277 ft</td></tr>
      <tr><td>Cormorant 11</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>314 ft</td></tr>
      <tr><td>Dauntless 11</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>351 ft</td></tr>
      <tr><td>Ember 11</td><td>Barge</td><td>Tampa</td><td>1970</td><td>388 ft</td></tr>
      <tr><td>Fathom 11</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>425 ft</td></tr>
      <tr><td>Gale 11</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>462 ft</td></tr>
      <tr><td>Halyard 11</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>499 ft</td></tr>
      <tr><td>Ironside 11</td><td>Tug</td><td>Galveston</td><td>2022</td><td>536 ft</td></tr>
      <tr><td>Juniper 11</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>573 ft</td></tr>
      <tr><td>Kestrel 11</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>610 ft</td></tr>
      <tr><td>Lodestar 11</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>647 ft</td></tr>
      <tr><td>Mistral 11</td><td>Barge</td><td>Tampa</td><td>2008</td><td>684 ft</td></tr>
      <tr><td>Nautilus 11</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>721 ft</td></tr>
      <tr><td>Osprey 11</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>758 ft</td></tr>
      <tr><td>Pelican 11</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>795 ft</td></tr>
      <tr><td>Quarterdeck 11</td><td>Tug</td><td>Galveston</td><td>1994</td><td>832 ft</td></tr>
      <tr><td>Riptide 11</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>869 ft</td></tr>
      <tr><td>Sextant 11</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>906 ft</td></tr>
      <tr><td>Tern 11</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>43 ft</td></tr>
      <tr><td>Albatross 12</td><td>Barge</td><td>Tampa</td><td>1980</td><td>80 ft</td></tr>
      <tr><td>Bluefin 12</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>117 ft</td></tr>
      <tr><td>Cormorant 12</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>154 ft</td></tr>
      <tr><td>Dauntless 12</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>191 ft</td></tr>
      <tr><td>Ember 12</td><td>Tug</td><td>Galveston</td><td>1966</td><td>228 ft</td></tr>
      <tr><td>Fathom 12</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>265 ft</td></tr>
      <tr><td>Gale 12</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>302 ft</td></tr>
      <tr><td>Halyard 12</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>339 ft</td></tr>
      <tr><td>Ironside 12</td><td>Barge</td><td>Tampa</td><td>2018</td><td>376 ft</td></tr>
      <tr><td>Juniper 12</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>413 ft</td></tr>
      <tr><td>Kestrel 12</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>450 ft</td></tr>
      <tr><td>Lodestar 12</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>487 ft</td></tr>
      <tr><td>Mistral 12</td><td>Tug</td><td>Galveston</td><td>2004</td><td>524 ft</td></tr>
      <tr><td>Nautilus 12</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>561 ft</td></tr>
      <tr><td>Osprey 12</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>598 ft</td></tr>
      <tr><td>Pelican 12</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>635 ft</td></tr>
      <tr><td>Quarterdeck 12</td><td>Barge</td><td>Tampa</td><td>1990</td><td>672 ft</td></tr>
      <tr><td>Riptide 12</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>709 ft</td></tr>
      <tr><td>Sextant 12</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>746 ft</td></tr>
      <tr><td>Tern 12</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>783 ft</td></tr>
      <tr><td>Albatross 13</td><td>Tug</td><td>Galveston</td><td>1976</td><td>820 ft</td></tr>
      <tr><td>Bluefin 13</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>857 ft</td></tr>
      <tr><td>Cormorant 13</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>894 ft</td></tr>
      <tr><td>Dauntless 13</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>931 ft</td></tr>
      <tr><td>Ember 13</td><td>Barge</td><td>Tampa</td><td>1962</td><td>68 ft</td></tr>
      <tr><td>Fathom 13</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>105 ft</td></tr>
      <tr><td>Gale 13</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>142 ft</td></tr>
      <tr><td>Halyard 13</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>179 ft</td></tr>
      <tr><td>Ironside 13</td><td>Tug</td><td>Galveston</td><td>2014</td><td>216 ft</td></tr>
      <tr><td>Juniper 13</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>253 ft</td></tr>
      <tr><td>Kestrel 13</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>290 ft</td></tr>
      <tr><td>Lodestar 13</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>327 ft</td></tr>
      <tr><td>Mistral 13</td><td>Barge</td><td>Tampa</td><td>2000</td><td>364 ft</td></tr>
      <tr><td>Nautilus 13</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>401 ft</td></tr>
      <tr><td>Osprey 13</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>438 ft</td></tr>
      <tr><td>Pelican 13</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>475 ft</td></tr>
      <tr><td>Quarterdeck 13</td><td>Tug</td><td>Galveston</td><td>1986</td><td>512 ft</td></tr>
      <tr><td>Riptide 13</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>549 ft</td></tr>
      <tr><td>Sextant 13</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>586 ft</td></tr>
      <tr><td>Tern 13</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>623 ft</td></tr>
      <tr><td>Albatross 14</td><td>Barge</td><td>Tampa</td><td>1972</td><td>660 ft</td></tr>
      <tr><td>Bluefin 14</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>697 ft</td></tr>
      <tr><td>Cormorant 14</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>734 ft</td></tr>
      <tr><td>Dauntless 14</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>771 ft</td></tr>
      <tr><td>Ember 14</td><td>Tug</td><td>Galveston</td><td>1958</td><td>808 ft</td></tr>
      <tr><td>Fathom 14</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>845 ft</td></tr>
      <tr><td>Gale 14</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>882 ft</td></tr>
      <tr><td>Halyard 14</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>919 ft</td></tr>
      <tr><td>Ironside 14</td><td>Barge</td><td>Tampa</td><td>2010</td><td>56 ft</td></tr>
      <tr><td>Juniper 14</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>93 ft</td></tr>
      <tr><td>Kestrel 14</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>130 ft</td></tr>
      <tr><td>Lodestar 14</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>167 ft</td></tr>
      <tr><td>Mistral 14</td><td>Tug</td><td>Galveston</td><td>1996</td><td>204 ft</td></tr>
      <tr><td>Nautilus 14</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>241 ft</td></tr>
      <tr><td>Osprey 14</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>278 ft</td></tr>
      <tr><td>Pelican 14</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>315 ft</td></tr>
      <tr><td>Quarterdeck 14</td><td>Barge</td><td>Tampa</td><td>1982</td><td>352 ft</td></tr>
      <tr><td>Riptide 14</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>389 ft</td></tr>
      <tr><td>Sextant 14</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>426 ft</td></tr>
      <tr><td>Tern 14</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>463 ft</td></tr>
      <tr><td>Albatross 15</td><td>Tug</td><td>Galveston</td><td>1968</td><td>500 ft</td></tr>
      <tr><td>Bluefin 15</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>537 ft</td></tr>
      <tr><td>Cormorant 15</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>574 ft</td></tr>
      <tr><td>Dauntless 15</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>611 ft</td></tr>
      <tr><td>Ember 15</td><td>Barge</td><td>Tampa</td><td>2020</td><td>648 ft</td></tr>
      <tr><td>Fathom 15</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>685 ft</td></tr>
      <tr><td>Gale 15</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>722 ft</td></tr>
      <tr><td>Halyard 15</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>759 ft</td></tr>
      <tr><td>Ironside 15</td><td>Tug</td><td>Galveston</td><td>2006</td><td>796 ft</td></tr>
      <tr><td>Juniper 15</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>833 ft</td></tr>
      <tr><td>Kestrel 15</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>870 ft</td></tr>
      <tr><td>Lodestar 15</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>907 ft</td></tr>
      <tr><td>Mistral 15</td><td>Barge</td><td>Tampa</td><td>1992</td><td>44 ft</td></tr>
      <tr><td>Nautilus 15</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>81 ft</td></tr>
      <tr><td>Osprey 15</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>118 ft</td></tr>
      <tr><td>Pelican 15</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>155 ft</td></tr>
      <tr><td>Quarterdeck 15</td><td>Tug</td><td>Galveston</td><td>1978</td><td>192 ft</td></tr>
      <tr><td>Riptide 15</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>229 ft</td></tr>
      <tr><td>Sextant 15</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>266 ft</td></tr>
      <tr><td>Tern 15</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>303 ft</td></tr>
      <tr><td>Albatross 16</td><td>Barge</td><td>Tampa</td><td>1964</td><td>340 ft</td></tr>
      <tr><td>Bluefin 16</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>377 ft</td></tr>
      <tr><td>Cormorant 16</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>414 ft</td></tr>
      <tr><td>Dauntless 16</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>451 ft</td></tr>
      <tr><td>Ember 16</td><td>Tug</td><td>Galveston</td><td>2016</td><td>488 ft</td></tr>
      <tr><td>Fathom 16</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>525 ft</td></tr>
      <tr><td>Gale 16</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>562 ft</td></tr>
      <tr><td>Halyard 16</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>599 ft</td></tr>
      <tr><td>Ironside 16</td><td>Barge</td><td>Tampa</td><td>2002</td><td>636 ft</td></tr>
      <tr><td>Juniper 16</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>673 ft</td></tr>
      <tr><td>Kestrel 16</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>710 ft</td></tr>
      <tr><td>Lodestar 16</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>747 ft</td></tr>
      <tr><td>Mistral 16</td><td>Tug</td><td>Galveston</td><td>1988</td><td>784 ft</td></tr>
      <tr><td>Nautilus 16</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>821 ft</td></tr>
      <tr><td>Osprey 16</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>858 ft</td></tr>
      <tr><td>Pelican 16</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>895 ft</td></tr>
      <tr><td>Quarterdeck 16</td><td>Barge</td><td>Tampa</td><td>1974</td><td>932 ft</td></tr>
      <tr><td>Riptide 16</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>69 ft</td></tr>
      <tr><td>Sextant 16</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>106 ft</td></tr>
      <tr><td>Tern 16</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>143 ft</td></tr>
      <tr><td>Albatross 17</td><td>Tug</td><td>Galveston</td><td>1960</td><td>180 ft</td></tr>
      <tr><td>Bluefin 17</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>217 ft</td></tr>
      <tr><td>Cormorant 17</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>254 ft</td></tr>
      <tr><td>Dauntless 17</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>291 ft</td></tr>
      <tr><td>Ember 17</td><td>Barge</td><td>Tampa</td><td>2012</td><td>328 ft</td></tr>
      <tr><td>Fathom 17</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>365 ft</td></tr>
      <tr><td>Gale 17</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>402 ft</td></tr>
      <tr><td>Halyard 17</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>439 ft</td></tr>
      <tr><td>Ironside 17</td><td>Tug</td><td>Galveston</td><td>1998</td><td>476 ft</td></tr>
      <tr><td>Juniper 17</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>513 ft</td></tr>
      <tr><td>Kestrel 17</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>550 ft</td></tr>
      <tr><td>Lodestar 17</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>587 ft</td></tr>
      <tr><td>Mistral 17</td><td>Barge</td><td>Tampa</td><td>1984</td><td>624 ft</td></tr>
      <tr><td>Nautilus 17</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>661 ft</td></tr>
      <tr><td>Osprey 17</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>698 ft</td></tr>
      <tr><td>Pelican 17</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>735 ft</td></tr>
      <tr><td>Quarterdeck 17</td><td>Tug</td><td>Galveston</td><td>1970</td><td>772 ft</td></tr>
      <tr><td>Riptide 17</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>809 ft</td></tr>
      <tr><td>Sextant 17</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>846 ft</td></tr>
      <tr><td>Tern 17</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>883 ft</td></tr>
      <tr><td>Albatross 18</td><td>Barge</td><td>Tampa</td><td>2022</td><td>920 ft</td></tr>
      <tr><td>Bluefin 18</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>57 ft</td></tr>
      <tr><td>Cormorant 18</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>94 ft</td></tr>
      <tr><td>Dauntless 18</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>131 ft</td></tr>
      <tr><td>Ember 18</td><td>Tug</td><td>Galveston</td><td>2008</td><td>168 ft</td></tr>
      <tr><td>Fathom 18</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>205 ft</td></tr>
      <tr><td>Gale 18</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>242 ft</td></tr>
      <tr><td>Halyard 18</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>279 ft</td></tr>
      <tr><td>Ironside 18</td><td>Barge</td><td>Tampa</td><td>1994</td><td>316 ft</td></tr>
      <tr><td>Juniper 18</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>353 ft</td></tr>
      <tr><td>Kestrel 18</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>390 ft</td></tr>
      <tr><td>Lodestar 18</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>427 ft</td></tr>
      <tr><td>Mistral 18</td><td>Tug</td><td>Galveston</td><td>1980</td><td>464 ft</td></tr>
      <tr><td>Nautilus 18</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>501 ft</td></tr>
      <tr><td>Osprey 18</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>538 ft</td></tr>
      <tr><td>Pelican 18</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>575 ft</td></tr>
      <tr><td>Quarterdeck 18</td><td>Barge</td><td>Tampa</td><td>1966</td><td>612 ft</td></tr>
      <tr><td>Riptide 18</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>649 ft</td></tr>
      <tr><td>Sextant 18</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>686 ft</td></tr>
      <tr><td>Tern 18</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>723 ft</td></tr>
      <tr><td>Albatross 19</td><td>Tug</td><td>Galveston</td><td>2018</td><td>760 ft</td></tr>
      <tr><td>Bluefin 19</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>797 ft</td></tr>
      <tr><td>Cormorant 19</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>834 ft</td></tr>
      <tr><td>Dauntless 19</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>871 ft</td></tr>
      <tr><td>Ember 19</td><td>Barge</td><td>Tampa</td><td>2004</td><td>908 ft</td></tr>
      <tr><td>Fathom 19</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>45 ft</td></tr>
      <tr><td>Gale 19</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>82 ft</td></tr>
      <tr><td>Halyard 19</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>119 ft</td></tr>
      <tr><td>Ironside 19</td><td>Tug</td><td>Galveston</td><td>1990</td><td>156 ft</td></tr>
      <tr><td>Juniper 19</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>193 ft</td></tr>
      <tr><td>Kestrel 19</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>230 ft</td></tr>
      <tr><td>Lodestar 19</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>267 ft</td></tr>
      <tr><td>Mistral 19</td><td>Barge</td><td>Tampa</td><td>1976</td><td>304 ft</td></tr>
      <tr><td>Nautilus 19</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>341 ft</td></tr>
      <tr><td>Osprey 19</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>378 ft</td></tr>
      <tr><td>Pelican 19</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>415 ft</td></tr>
      <tr><td>Quarterdeck 19</td><td>Tug</td><td>Galveston</td><td>1962</td><td>452 ft</td></tr>
      <tr><td>Riptide 19</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>489 ft</td></tr>
      <tr><td>Sextant 19</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>526 ft</td></tr>
      <tr><td>Tern 19</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>563 ft</td></tr>
      <tr><td>Albatross 20</td><td>Barge</td><td>Tampa</td><td>2014</td><td>600 ft</td></tr>
      <tr><td>Bluefin 20</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>637 ft</td></tr>
      <tr><td>Cormorant 20</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>674 ft</td></tr>
      <tr><td>Dauntless 20</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>711 ft</td></tr>
      <tr><td>Ember 20</td><td>Tug</td><td>Galveston</td><td>2000</td><td>748 ft</td></tr>
      <tr><td>Fathom 20</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>785 ft</td></tr>
      <tr><td>Gale 20</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>822 ft</td></tr>
      <tr><td>Halyard 20</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>859 ft</td></tr>
      <tr><td>Ironside 20</td><td>Barge</td><td>Tampa</td><td>1986</td><td>896 ft</td></tr>
      <tr><td>Juniper 20</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>933 ft</td></tr>
      <tr><td>Kestrel 20</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>70 ft</td></tr>
      <tr><td>Lodestar 20</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>107 ft</td></tr>
      <tr><td>Mistral 20</td><td>Tug</td><td>Galveston</td><td>1972</td><td>144 ft</td></tr>
      <tr><td>Nautilus 20</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>181 ft</td></tr>
      <tr><td>Osprey 20</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>218 ft</td></tr>
      <tr><td>Pelican 20</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>255 ft</td></tr>
      <tr><td>Quarterdeck 20</td><td>Barge</td><td>Tampa</td><td>1958</td><td>292 ft</td></tr>
      <tr><td>Riptide 20</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>329 ft</td></tr>
      <tr><td>Sextant 20</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>366 ft</td></tr>
      <tr><td>Tern 20</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>403 ft</td></tr>
      <tr><td>Albatross 21</td><td>Tug</td><td>Galveston</td><td>2010</td><td>440 ft</td></tr>
      <tr><td>Bluefin 21</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>477 ft</td></tr>
      <tr><td>Cormorant 21</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>514 ft</td></tr>
      <tr><td>Dauntless 21</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>551 ft</td></tr>
      <tr><td>Ember 21</td><td>Barge</td><td>Tampa</td><td>1996</td><td>588 ft</td></tr>
      <tr><td>Fathom 21</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>625 ft</td></tr>
      <tr><td>Gale 21</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>662 ft</td></tr>
      <tr><td>Halyard 21</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>699 ft</td></tr>
      <tr><td>Ironside 21</td><td>Tug</td><td>Galveston</td><td>1982</td><td>736 ft</td></tr>
      <tr><td>Juniper 21</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>773 ft</td></tr>
      <tr><td>Kestrel 21</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>810 ft</td></tr>
      <tr><td>Lodestar 21</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>847 ft</td></tr>
      <tr><td>Mistral 21</td><td>Barge</td><td>Tampa</td><td>1968</td><td>884 ft</td></tr>
      <tr><td>Nautilus 21</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>921 ft</td></tr>
      <tr><td>Osprey 21</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>58 ft</td></tr>
      <tr><td>Pelican 21</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>95 ft</td></tr>
      <tr><td>Quarterdeck 21</td><td>Tug</td><td>Galveston</td><td>2020</td><td>132 ft</td></tr>
      <tr><td>Riptide 21</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>169 ft</td></tr>
      <tr><td>Sextant 21</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>206 ft</td></tr>
      <tr><td>Tern 21</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>243 ft</td></tr>
      <tr><td>Albatross 22</td><td>Barge</td><td>Tampa</td><td>2006</td><td>280 ft</td></tr>
      <tr><td>Bluefin 22</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>317 ft</td></tr>
      <tr><td>Cormorant 22</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>354 ft</td></tr>
      <tr><td>Dauntless 22</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>391 ft</td></tr>
      <tr><td>Ember 22</td><td>Tug</td><td>Galveston</td><td>1992</td><td>428 ft</td></tr>
      <tr><td>Fathom 22</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>465 ft</td></tr>
      <tr><td>Gale 22</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>502 ft</td></tr>
      <tr><td>Halyard 22</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>539 ft</td></tr>
      <tr><td>Ironside 22</td><td>Barge</td><td>Tampa</td><td>1978</td><td>576 ft</td></tr>
      <tr><td>Juniper 22</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>613 ft</td></tr>
      <tr><td>Kestrel 22</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>650 ft</td></tr>
      <tr><td>Lodestar 22</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>687 ft</td></tr>
      <tr><td>Mistral 22</td><td>Tug</td><td>Galveston</td><td>1964</td><td>724 ft</td></tr>
      <tr><td>Nautilus 22</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>761 ft</td></tr>
      <tr><td>Osprey 22</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>798 ft</td></tr>
      <tr><td>Pelican 22</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>835 ft</td></tr>
      <tr><td>Quarterdeck 22</td><td>Barge</td><td>Tampa</td><td>2016</td><td>872 ft</td></tr>
      <tr><td>Riptide 22</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>909 ft</td></tr>
      <tr><td>Sextant 22</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>46 ft</td></tr>
      <tr><td>Tern 22</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>83 ft</td></tr>
      <tr><td>Albatross 23</td><td>Tug</td><td>Galveston</td><td>2002</td><td>120 ft</td></tr>
      <tr><td>Bluefin 23</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>157 ft</td></tr>
      <tr><td>Cormorant 23</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>194 ft</td></tr>
      <tr><td>Dauntless 23</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>231 ft</td></tr>
      <tr><td>Ember 23</td><td>Barge</td><td>Tampa</td><td>1988</td><td>268 ft</td></tr>
      <tr><td>Fathom 23</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>305 ft</td></tr>
      <tr><td>Gale 23</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>342 ft</td></tr>
      <tr><td>Halyard 23</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>379 ft</td></tr>
      <tr><td>Ironside 23</td><td>Tug</td><td>Galveston</td><td>1974</td><td>416 ft</td></tr>
      <tr><td>Juniper 23</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>453 ft</td></tr>
      <tr><td>Kestrel 23</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>490 ft</td></tr>
      <tr><td>Lodestar 23</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>527 ft</td></tr>
      <tr><td>Mistral 23</td><td>Barge</td><td>Tampa</td><td>1960</td><td>564 ft</td></tr>
      <tr><td>Nautilus 23</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>601 ft</td></tr>
      <tr><td>Osprey 23</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>638 ft</td></tr>
      <tr><td>Pelican 23</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>675 ft</td></tr>
      <tr><td>Quarterdeck 23</td><td>Tug</td><td>Galveston</td><td>2012</td><td>712 ft</td></tr>
      <tr><td>Riptide 23</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>749 ft</td></tr>
      <tr><td>Sextant 23</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>786 ft</td></tr>
      <tr><td>Tern 23</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>823 ft</td></tr>
      <tr><td>Albatross 24</td><td>Barge</td><td>Tampa</td><td>1998</td><td>860 ft</td></tr>
      <tr><td>Bluefin 24</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>897 ft</td></tr>
      <tr><td>Cormorant 24</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>934 ft</td></tr>
      <tr><td>Dauntless 24</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>71 ft</td></tr>
      <tr><td>Ember 24</td><td>Tug</td><td>Galveston</td><td>1984</td><td>108 ft</td></tr>
      <tr><td>Fathom 24</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>145 ft</td></tr>
      <tr><td>Gale 24</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>182 ft</td></tr>
      <tr><td>Halyard 24</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>219 ft</td></tr>
      <tr><td>Ironside 24</td><td>Barge</td><td>Tampa</td><td>1970</td><td>256 ft</td></tr>
      <tr><td>Juniper 24</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>293 ft</td></tr>
      <tr><td>Kestrel 24</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>330 ft</td></tr>
      <tr><td>Lodestar 24</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>367 ft</td></tr>
      <tr><td>Mistral 24</td><td>Tug</td><td>Galveston</td><td>2022</td><td>404 ft</td></tr>
      <tr><td>Nautilus 24</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>441 ft</td></tr>
      <tr><td>Osprey 24</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>478 ft</td></tr>
      <tr><td>Pelican 24</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>515 ft</td></tr>
      <tr><td>Quarterdeck 24</td><td>Barge</td><td>Tampa</td><td>2008</td><td>552 ft</td></tr>
      <tr><td>Riptide 24</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>589 ft</td></tr>
      <tr><td>Sextant 24</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>626 ft</td></tr>
      <tr><td>Tern 24</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>663 ft</td></tr>
      <tr><td>Albatross 25</td><td>Tug</td><td>Galveston</td><td>1994</td><td>700 ft</td></tr>
      <tr><td>Bluefin 25</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>737 ft</td></tr>
      <tr><td>Cormorant 25</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>774 ft</td></tr>
      <tr><td>Dauntless 25</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>811 ft</td></tr>
      <tr><td>Ember 25</td><td>Barge</td><td>Tampa</td><td>1980</td><td>848 ft</td></tr>
      <tr><td>Fathom 25</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>885 ft</td></tr>
      <tr><td>Gale 25</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>922 ft</td></tr>
      <tr><td>Halyard 25</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>59 ft</td></tr>
      <tr><td>Ironside 25</td><td>Tug</td><td>Galveston</td><td>1966</td><td>96 ft</td></tr>
      <tr><td>Juniper 25</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>133 ft</td></tr>
      <tr><td>Kestrel 25</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>170 ft</td></tr>
      <tr><td>Lodestar 25</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>207 ft</td></tr>
      <tr><td>Mistral 25</td><td>Barge</td><td>Tampa</td><td>2018</td><td>244 ft</td></tr>
      <tr><td>Nautilus 25</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>281 ft</td></tr>
      <tr><td>Osprey 25</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>318 ft</td></tr>
      <tr><td>Pelican 25</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>355 ft</td></tr>
      <tr><td>Quarterdeck 25</td><td>Tug</td><td>Galveston</td><td>2004</td><td>392 ft</td></tr>
      <tr><td>Riptide 25</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>429 ft</td></tr>
      <tr><td>Sextant 25</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>466 ft</td></tr>
      <tr><td>Tern 25</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>503 ft</td></tr>
      <tr><td>Albatross 26</td><td>Barge</td><td>Tampa</td><td>1990</td><td>540 ft</td></tr>
      <tr><td>Bluefin 26</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>577 ft</td></tr>
      <tr><td>Cormorant 26</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>614 ft</td></tr>
      <tr><td>Dauntless 26</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>651 ft</td></tr>
      <tr><td>Ember 26</td><td>Tug</td><td>Galveston</td><td>1976</td><td>688 ft</td></tr>
      <tr><td>Fathom 26</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>725 ft</td></tr>
      <tr><td>Gale 26</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>762 ft</td></tr>
      <tr><td>Halyard 26</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>799 ft</td></tr>
      <tr><td>Ironside 26</td><td>Barge</td><td>Tampa</td><td>1962</td><td>836 ft</td></tr>
      <tr><td>Juniper 26</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>873 ft</td></tr>
      <tr><td>Kestrel 26</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>910 ft</td></tr>
      <tr><td>Lodestar 26</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>47 ft</td></tr>
      <tr><td>Mistral 26</td><td>Tug</td><td>Galveston</td><td>2014</td><td>84 ft</td></tr>
      <tr><td>Nautilus 26</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>121 ft</td></tr>
      <tr><td>Osprey 26</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>158 ft</td></tr>
      <tr><td>Pelican 26</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>195 ft</td></tr>
      <tr><td>Quarterdeck 26</td><td>Barge</td><td>Tampa</td><td>2000</td><td>232 ft</td></tr>
      <tr><td>Riptide 26</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>269 ft</td></tr>
      <tr><td>Sextant 26</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>306 ft</td></tr>
      <tr><td>Tern 26</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>343 ft</td></tr>
      <tr><td>Albatross 27</td><td>Tug</td><td>Galveston</td><td>1986</td><td>380 ft</td></tr>
      <tr><td>Bluefin 27</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>417 ft</td></tr>
      <tr><td>Cormorant 27</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>454 ft</td></tr>
      <tr><td>Dauntless 27</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>491 ft</td></tr>
      <tr><td>Ember 27</td><td>Barge</td><td>Tampa</td><td>1972</td><td>528 ft</td></tr>
      <tr><td>Fathom 27</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>565 ft</td></tr>
      <tr><td>Gale 27</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>602 ft</td></tr>
      <tr><td>Halyard 27</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>639 ft</td></tr>
      <tr><td>Ironside 27</td><td>Tug</td><td>Galveston</td><td>1958</td><td>676 ft</td></tr>
      <tr><td>Juniper 27</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>713 ft</td></tr>
      <tr><td>Kestrel 27</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>750 ft</td></tr>
      <tr><td>Lodestar 27</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>787 ft</td></tr>
      <tr><td>Mistral 27</td><td>Barge</td><td>Tampa</td><td>2010</td><td>824 ft</td></tr>
      <tr><td>Nautilus 27</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>861 ft</td></tr>
      <tr><td>Osprey 27</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>898 ft</td></tr>
      <tr><td>Pelican 27</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>935 ft</td></tr>
      <tr><td>Quarterdeck 27</td><td>Tug</td><td>Galveston</td><td>1996</td><td>72 ft</td></tr>
      <tr><td>Riptide 27</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>109 ft</td></tr>
      <tr><td>Sextant 27</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>146 ft</td></tr>
      <tr><td>Tern 27</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>183 ft</td></tr>
      <tr><td>Albatross 28</td><td>Barge</td><td>Tampa</td><td>1982</td><td>220 ft</td></tr>
      <tr><td>Bluefin 28</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>257 ft</td></tr>
      <tr><td>Cormorant 28</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>294 ft</td></tr>
      <tr><td>Dauntless 28</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>331 ft</td></tr>
      <tr><td>Ember 28</td><td>Tug</td><td>Galveston</td><td>1968</td><td>368 ft</td></tr>
      <tr><td>Fathom 28</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>405 ft</td></tr>
      <tr><td>Gale 28</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>442 ft</td></tr>
      <tr><td>Halyard 28</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>479 ft</td></tr>
      <tr><td>Ironside 28</td><td>Barge</td><td>Tampa</td><td>2020</td><td>516 ft</td></tr>
      <tr><td>Juniper 28</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>553 ft</td></tr>
      <tr><td>Kestrel 28</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>590 ft</td></tr>
      <tr><td>Lodestar 28</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>627 ft</td></tr>
      <tr><td>Mistral 28</td><td>Tug</td><td>Galveston</td><td>2006</td><td>664 ft</td></tr>
      <tr><td>Nautilus 28</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>701 ft</td></tr>
      <tr><td>Osprey 28</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>738 ft</td></tr>
      <tr><td>Pelican 28</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>775 ft</td></tr>
      <tr><td>Quarterdeck 28</td><td>Barge</td><td>Tampa</td><td>1992</td><td>812 ft</td></tr>
      <tr><td>Riptide 28</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>849 ft</td></tr>
      <tr><td>Sextant 28</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>886 ft</td></tr>
      <tr><td>Tern 28</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>923 ft</td></tr>
      <tr><td>Albatross 29</td><td>Tug</td><td>Galveston</td><td>1978</td><td>60 ft</td></tr>
      <tr><td>Bluefin 29</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>97 ft</td></tr>
      <tr><td>Cormorant 29</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>134 ft</td></tr>
      <tr><td>Dauntless 29</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>171 ft</td></tr>
      <tr><td>Ember 29</td><td>Barge</td><td>Tampa</td><td>1964</td><td>208 ft</td></tr>
      <tr><td>Fathom 29</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>245 ft</td></tr>
      <tr><td>Gale 29</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>282 ft</td></tr>
      <tr><td>Halyard 29</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>319 ft</td></tr>
      <tr><td>Ironside 29</td><td>Tug</td><td>Galveston</td><td>2016</td><td>356 ft</td></tr>
      <tr><td>Juniper 29</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>393 ft</td></tr>
      <tr><td>Kestrel 29</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>430 ft</td></tr>
      <tr><td>Lodestar 29</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>467 ft</td></tr>
      <tr><td>Mistral 29</td><td>Barge</td><td>Tampa</td><td>2002</td><td>504 ft</td></tr>
      <tr><td>Nautilus 29</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>541 ft</td></tr>
      <tr><td>Osprey 29</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>578 ft</td></tr>
      <tr><td>Pelican 29</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>615 ft</td></tr>
      <tr><td>Quarterdeck 29</td><td>Tug</td><td>Galveston</td><td>1988</td><td>652 ft</td></tr>
      <tr><td>Riptide 29</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>689 ft</td></tr>
      <tr><td>Sextant 29</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>726 ft</td></tr>
      <tr><td>Tern 29</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>763 ft</td></tr>
      <tr><td>Albatross 30</td><td>Barge</td><td>Tampa</td><td>1974</td><td>800 ft</td></tr>
      <tr><td>Bluefin 30</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>837 ft</td></tr>
      <tr><td>Cormorant 30</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>874 ft</td></tr>
      <tr><td>Dauntless 30</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>911 ft</td></tr>
      <tr><td>Ember 30</td><td>Tug</td><td>Galveston</td><td>1960</td><td>48 ft</td></tr>
      <tr><td>Fathom 30</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>85 ft</td></tr>
      <tr><td>Gale 30</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>122 ft</td></tr>
      <tr><td>Halyard 30</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>159 ft</td></tr>
      <tr><td>Ironside 30</td><td>Barge</td><td>Tampa</td><td>2012</td><td>196 ft</td></tr>
      <tr><td>Juniper 30</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>233 ft</td></tr>
      <tr><td>Kestrel 30</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>270 ft</td></tr>
      <tr><td>Lodestar 30</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>307 ft</td></tr>
      <tr><td>Mistral 30</td><td>Tug</td><td>Galveston</td><td>1998</td><td>344 ft</td></tr>
      <tr><td>Nautilus 30</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>381 ft</td></tr>
      <tr><td>Osprey 30</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>418 ft</td></tr>
      <tr><td>Pelican 30</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>455 ft</td></tr>
      <tr><td>Quarterdeck 30</td><td>Barge</td><td>Tampa</td><td>1984</td><td>492 ft</td></tr>
      <tr><td>Riptide 30</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>529 ft</td></tr>
      <tr><td>Sextant 30</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>566 ft</td></tr>
      <tr><td>Tern 30</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>603 ft</td></tr>
      <tr><td>Albatross 31</td><td>Tug</td><td>Galveston</td><td>1970</td><td>640 ft</td></tr>
      <tr><td>Bluefin 31</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>677 ft</td></tr>
      <tr><td>Cormorant 31</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>714 ft</td></tr>
      <tr><td>Dauntless 31</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>751 ft</td></tr>
      <tr><td>Ember 31</td><td>Barge</td><td>Tampa</td><td>2022</td><td>788 ft</td></tr>
      <tr><td>Fathom 31</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>825 ft</td></tr>
      <tr><td>Gale 31</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>862 ft</td></tr>
      <tr><td>Halyard 31</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>899 ft</td></tr>
      <tr><td>Ironside 31</td><td>Tug</td><td>Galveston</td><td>2008</td><td>936 ft</td></tr>
      <tr><td>Juniper 31</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>73 ft</td></tr>
      <tr><td>Kestrel 31</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>110 ft</td></tr>
      <tr><td>Lodestar 31</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>147 ft</td></tr>
      <tr><td>Mistral 31</td><td>Barge</td><td>Tampa</td><td>1994</td><td>184 ft</td></tr>
      <tr><td>Nautilus 31</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>221 ft</td></tr>
      <tr><td>Osprey 31</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>258 ft</td></tr>
      <tr><td>Pelican 31</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>295 ft</td></tr>
      <tr><td>Quarterdeck 31</td><td>Tug</td><td>Galveston</td><td>1980</td><td>332 ft</td></tr>
      <tr><td>Riptide 31</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>369 ft</td></tr>
      <tr><td>Sextant 31</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>406 ft</td></tr>
      <tr><td>Tern 31</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>443 ft</td></tr>
      <tr><td>Albatross 32</td><td>Barge</td><td>Tampa</td><td>1966</td><td>480 ft</td></tr>
      <tr><td>Bluefin 32</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>517 ft</td></tr>
      <tr><td>Cormorant 32</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>554 ft</td></tr>
      <tr><td>Dauntless 32</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>591 ft</td></tr>
      <tr><td>Ember 32</td><td>Tug</td><td>Galveston</td><td>2018</td><td>628 ft</td></tr>
      <tr><td>Fathom 32</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>665 ft</td></tr>
      <tr><td>Gale 32</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>702 ft</td></tr>
      <tr><td>Halyard 32</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>739 ft</td></tr>
      <tr><td>Ironside 32</td><td>Barge</td><td>Tampa</td><td>2004</td><td>776 ft</td></tr>
      <tr><td>Juniper 32</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>813 ft</td></tr>
      <tr><td>Kestrel 32</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>850 ft</td></tr>
      <tr><td>Lodestar 32</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>887 ft</td></tr>
      <tr><td>Mistral 32</td><td>Tug</td><td>Galveston</td><td>1990</td><td>924 ft</td></tr>
      <tr><td>Nautilus 32</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>61 ft</td></tr>
      <tr><td>Osprey 32</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>98 ft</td></tr>
      <tr><td>Pelican 32</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>135 ft</td></tr>
      <tr><td>Quarterdeck 32</td><td>Barge</td><td>Tampa</td><td>1976</td><td>172 ft</td></tr>
      <tr><td>Riptide 32</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>209 ft</td></tr>
      <tr><td>Sextant 32</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>246 ft</td></tr>
      <tr><td>Tern 32</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>283 ft</td></tr>
      <tr><td>Albatross 33</td><td>Tug</td><td>Galveston</td><td>1962</td><td>320 ft</td></tr>
      <tr><td>Bluefin 33</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>357 ft</td></tr>
      <tr><td>Cormorant 33</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>394 ft</td></tr>
      <tr><td>Dauntless 33</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>431 ft</td></tr>
      <tr><td>Ember 33</td><td>Barge</td><td>Tampa</td><td>2014</td><td>468 ft</td></tr>
      <tr><td>Fathom 33</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>505 ft</td></tr>
      <tr><td>Gale 33</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>542 ft</td></tr>
      <tr><td>Halyard 33</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>579 ft</td></tr>
      <tr><td>Ironside 33</td><td>Tug</td><td>Galveston</td><td>2000</td><td>616 ft</td></tr>
      <tr><td>Juniper 33</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>653 ft</td></tr>
      <tr><td>Kestrel 33</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>690 ft</td></tr>
      <tr><td>Lodestar 33</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>727 ft</td></tr>
      <tr><td>Mistral 33</td><td>Barge</td><td>Tampa</td><td>1986</td><td>764 ft</td></tr>
      <tr><td>Nautilus 33</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>801 ft</td></tr>
      <tr><td>Osprey 33</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>838 ft</td></tr>
      <tr><td>Pelican 33</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>875 ft</td></tr>
      <tr><td>Quarterdeck 33</td><td>Tug</td><td>Galveston</td><td>1972</td><td>912 ft</td></tr>
      <tr><td>Riptide 33</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>49 ft</td></tr>
      <tr><td>Sextant 33</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>86 ft</td></tr>
      <tr><td>Tern 33</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>123 ft</td></tr>
      <tr><td>Albatross 34</td><td>Barge</td><td>Tampa</td><td>1958</td><td>160 ft</td></tr>
      <tr><td>Bluefin 34</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>197 ft</td></tr>
      <tr><td>Cormorant 34</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>234 ft</td></tr>
      <tr><td>Dauntless 34</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>271 ft</td></tr>
      <tr><td>Ember 34</td><td>Tug</td><td>Galveston</td><td>2010</td><td>308 ft</td></tr>
      <tr><td>Fathom 34</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>345 ft</td></tr>
      <tr><td>Gale 34</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>382 ft</td></tr>
      <tr><td>Halyard 34</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>419 ft</td></tr>
      <tr><td>Ironside 34</td><td>Barge</td><td>Tampa</td><td>1996</td><td>456 ft</td></tr>
      <tr><td>Juniper 34</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>493 ft</td></tr>
      <tr><td>Kestrel 34</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>530 ft</td></tr>
      <tr><td>Lodestar 34</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>567 ft</td></tr>
      <tr><td>Mistral 34</td><td>Tug</td><td>Galveston</td><td>1982</td><td>604 ft</td></tr>
      <tr><td>Nautilus 34</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>641 ft</td></tr>
      <tr><td>Osprey 34</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>678 ft</td></tr>
      <tr><td>Pelican 34</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>715 ft</td></tr>
      <tr><td>Quarterdeck 34</td><td>Barge</td><td>Tampa</td><td>1968</td><td>752 ft</td></tr>
      <tr><td>Riptide 34</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>789 ft</td></tr>
      <tr><td>Sextant 34</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>826 ft</td></tr>
      <tr><td>Tern 34</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>863 ft</td></tr>
      <tr><td>Albatross 35</td><td>Tug</td><td>Galveston</td><td>2020</td><td>900 ft</td></tr>
      <tr><td>Bluefin 35</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>937 ft</td></tr>
      <tr><td>Cormorant 35</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>74 ft</td></tr>
      <tr><td>Dauntless 35</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>111 ft</td></tr>
      <tr><td>Ember 35</td><td>Barge</td><td>Tampa</td><td>2006</td><td>148 ft</td></tr>
      <tr><td>Fathom 35</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>185 ft</td></tr>
      <tr><td>Gale 35</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>222 ft</td></tr>
      <tr><td>Halyard 35</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>259 ft</td></tr>
      <tr><td>Ironside 35</td><td>Tug</td><td>Galveston</td><td>1992</td><td>296 ft</td></tr>
      <tr><td>Juniper 35</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>333 ft</td></tr>
      <tr><td>Kestrel 35</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>370 ft</td></tr>
      <tr><td>Lodestar 35</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>407 ft</td></tr>
      <tr><td>Mistral 35</td><td>Barge</td><td>Tampa</td><td>1978</td><td>444 ft</td></tr>
      <tr><td>Nautilus 35</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>481 ft</td></tr>
      <tr><td>Osprey 35</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>518 ft</td></tr>
      <tr><td>Pelican 35</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>555 ft</td></tr>
      <tr><td>Quarterdeck 35</td><td>Tug</td><td>Galveston</td><td>1964</td><td>592 ft</td></tr>
      <tr><td>Riptide 35</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>629 ft</td></tr>
      <tr><td>Sextant 35</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>666 ft</td></tr>
      <tr><td>Tern 35</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>703 ft</td></tr>
      <tr><td>Albatross 36</td><td>Barge</td><td>Tampa</td><td>2016</td><td>740 ft</td></tr>
      <tr><td>Bluefin 36</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>777 ft</td></tr>
      <tr><td>Cormorant 36</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>814 ft</td></tr>
      <tr><td>Dauntless 36</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>851 ft</td></tr>
      <tr><td>Ember 36</td><td>Tug</td><td>Galveston</td><td>2002</td><td>888 ft</td></tr>
      <tr><td>Fathom 36</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>925 ft</td></tr>
      <tr><td>Gale 36</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>62 ft</td></tr>
      <tr><td>Halyard 36</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>99 ft</td></tr>
      <tr><td>Ironside 36</td><td>Barge</td><td>Tampa</td><td>1988</td><td>136 ft</td></tr>
      <tr><td>Juniper 36</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>173 ft</td></tr>
      <tr><td>Kestrel 36</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>210 ft</td></tr>
      <tr><td>Lodestar 36</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>247 ft</td></tr>
      <tr><td>Mistral 36</td><td>Tug</td><td>Galveston</td><td>1974</td><td>284 ft</td></tr>
      <tr><td>Nautilus 36</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>321 ft</td></tr>
      <tr><td>Osprey 36</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>358 ft</td></tr>
      <tr><td>Pelican 36</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>395 ft</td></tr>
      <tr><td>Quarterdeck 36</td><td>Barge</td><td>Tampa</td><td>1960</td><td>432 ft</td></tr>
      <tr><td>Riptide 36</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>469 ft</td></tr>
      <tr><td>Sextant 36</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>506 ft</td></tr>
      <tr><td>Tern 36</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>543 ft</td></tr>
      <tr><td>Albatross 37</td><td>Tug</td><td>Galveston</td><td>2012</td><td>580 ft</td></tr>
      <tr><td>Bluefin 37</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>617 ft</td></tr>
      <tr><td>Cormorant 37</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>654 ft</td></tr>
      <tr><td>Dauntless 37</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>691 ft</td></tr>
      <tr><td>Ember 37</td><td>Barge</td><td>Tampa</td><td>1998</td><td>728 ft</td></tr>
      <tr><td>Fathom 37</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>765 ft</td></tr>
      <tr><td>Gale 37</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>802 ft</td></tr>
      <tr><td>Halyard 37</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>839 ft</td></tr>
      <tr><td>Ironside 37</td><td>Tug</td><td>Galveston</td><td>1984</td><td>876 ft</td></tr>
      <tr><td>Juniper 37</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>913 ft</td></tr>
      <tr><td>Kestrel 37</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>50 ft</td></tr>
      <tr><td>Lodestar 37</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>87 ft</td></tr>
      <tr><td>Mistral 37</td><td>Barge</td><td>Tampa</td><td>1970</td><td>124 ft</td></tr>
      <tr><td>Nautilus 37</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>161 ft</td></tr>
      <tr><td>Osprey 37</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>198 ft</td></tr>
      <tr><td>Pelican 37</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>235 ft</td></tr>
      <tr><td>Quarterdeck 37</td><td>Tug</td><td>Galveston</td><td>2022</td><td>272 ft</td></tr>
      <tr><td>Riptide 37</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>309 ft</td></tr>
      <tr><td>Sextant 37</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>346 ft</td></tr>
      <tr><td>Tern 37</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>383 ft</td></tr>
      <tr><td>Albatross 38</td><td>Barge</td><td>Tampa</td><td>2008</td><td>420 ft</td></tr>
      <tr><td>Bluefin 38</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>457 ft</td></tr>
      <tr><td>Cormorant 38</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>494 ft</td></tr>
      <tr><td>Dauntless 38</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>531 ft</td></tr>
      <tr><td>Ember 38</td><td>Tug</td><td>Galveston</td><td>1994</td><td>568 ft</td></tr>
      <tr><td>Fathom 38</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>605 ft</td></tr>
      <tr><td>Gale 38</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>642 ft</td></tr>
      <tr><td>Halyard 38</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>679 ft</td></tr>
      <tr><td>Ironside 38</td><td>Barge</td><td>Tampa</td><td>1980</td><td>716 ft</td></tr>
      <tr><td>Juniper 38</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>753 ft</td></tr>
      <tr><td>Kestrel 38</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>790 ft</td></tr>
      <tr><td>Lodestar 38</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>827 ft</td></tr>
      <tr><td>Mistral 38</td><td>Tug</td><td>Galveston</td><td>1966</td><td>864 ft</td></tr>
      <tr><td>Nautilus 38</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>901 ft</td></tr>
      <tr><td>Osprey 38</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>938 ft</td></tr>
      <tr><td>Pelican 38</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>75 ft</td></tr>
      <tr><td>Quarterdeck 38</td><td>Barge</td><td>Tampa</td><td>2018</td><td>112 ft</td></tr>
      <tr><td>Riptide 38</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>149 ft</td></tr>
      <tr><td>Sextant 38</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>186 ft</td></tr>
      <tr><td>Tern 38</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>223 ft</td></tr>
      <tr><td>Albatross 39</td><td>Tug</td><td>Galveston</td><td>2004</td><td>260 ft</td></tr>
      <tr><td>Bluefin 39</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>297 ft</td></tr>
      <tr><td>Cormorant 39</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>334 ft</td></tr>
      <tr><td>Dauntless 39</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>371 ft</td></tr>
      <tr><td>Ember 39</td><td>Barge</td><td>Tampa</td><td>1990</td><td>408 ft</td></tr>
      <tr><td>Fathom 39</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>445 ft</td></tr>
      <tr><td>Gale 39</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>482 ft</td></tr>
      <tr><td>Halyard 39</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>519 ft</td></tr>
      <tr><td>Ironside 39</td><td>Tug</td><td>Galveston</td><td>1976</td><td>556 ft</td></tr>
      <tr><td>Juniper 39</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>593 ft</td></tr>
      <tr><td>Kestrel 39</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>630 ft</td></tr>
      <tr><td>Lodestar 39</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>667 ft</td></tr>
      <tr><td>Mistral 39</td><td>Barge</td><td>Tampa</td><td>1962</td><td>704 ft</td></tr>
      <tr><td>Nautilus 39</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>741 ft</td></tr>
      <tr><td>Osprey 39</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>778 ft</td></tr>
      <tr><td>Pelican 39</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>815 ft</td></tr>
      <tr><td>Quarterdeck 39</td><td>Tug</td><td>Galveston</td><td>2014</td><td>852 ft</td></tr>
      <tr><td>Riptide 39</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>889 ft</td></tr>
      <tr><td>Sextant 39</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>926 ft</td></tr>
      <tr><td>Tern 39</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>63 ft</td></tr>
      <tr><td>Albatross 40</td><td>Barge</td><td>Tampa</td><td>2000</td><td>100 ft</td></tr>
      <tr><td>Bluefin 40</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>137 ft</td></tr>
      <tr><td>Cormorant 40</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>174 ft</td></tr>
      <tr><td>Dauntless 40</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>211 ft</td></tr>
      <tr><td>Ember 40</td><td>Tug</td><td>Galveston</td><td>1986</td><td>248 ft</td></tr>
      <tr><td>Fathom 40</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>285 ft</td></tr>
      <tr><td>Gale 40</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>322 ft</td></tr>
      <tr><td>Halyard 40</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>359 ft</td></tr>
      <tr><td>Ironside 40</td><td>Barge</td><td>Tampa</td><td>1972</td><td>396 ft</td></tr>
      <tr><td>Juniper 40</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>433 ft</td></tr>
      <tr><td>Kestrel 40</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>470 ft</td></tr>
      <tr><td>Lodestar 40</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>507 ft</td></tr>
      <tr><td>Mistral 40</td><td>Tug</td><td>Galveston</td><td>1958</td><td>544 ft</td></tr>
      <tr><td>Nautilus 40</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>581 ft</td></tr>
      <tr><td>Osprey 40</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>618 ft</td></tr>
      <tr><td>Pelican 40</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>655 ft</td></tr>
      <tr><td>Quarterdeck 40</td><td>Barge</td><td>Tampa</td><td>2010</td><td>692 ft</td></tr>
      <tr><td>Riptide 40</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>729 ft</td></tr>
      <tr><td>Sextant 40</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>766 ft</td></tr>
      <tr><td>Tern 40</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>803 ft</td></tr>
      <tr><td>Albatross 41</td><td>Tug</td><td>Galveston</td><td>1996</td><td>840 ft</td></tr>
      <tr><td>Bluefin 41</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>877 ft</td></tr>
      <tr><td>Cormorant 41</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>914 ft</td></tr>
      <tr><td>Dauntless 41</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>51 ft</td></tr>
      <tr><td>Ember 41</td><td>Barge</td><td>Tampa</td><td>1982</td><td>88 ft</td></tr>
      <tr><td>Fathom 41</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>125 ft</td></tr>
      <tr><td>Gale 41</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>162 ft</td></tr>
      <tr><td>Halyard 41</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>199 ft</td></tr>
      <tr><td>Ironside 41</td><td>Tug</td><td>Galveston</td><td>1968</td><td>236 ft</td></tr>
      <tr><td>Juniper 41</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>273 ft</td></tr>
      <tr><td>Kestrel 41</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>310 ft</td></tr>
      <tr><td>Lodestar 41</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>347 ft</td></tr>
      <tr><td>Mistral 41</td><td>Barge</td><td>Tampa</td><td>2020</td><td>384 ft</td></tr>
      <tr><td>Nautilus 41</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>421 ft</td></tr>
      <tr><td>Osprey 41</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>458 ft</td></tr>
      <tr><td>Pelican 41</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>495 ft</td></tr>
      <tr><td>Quarterdeck 41</td><td>Tug</td><td>Galveston</td><td>2006</td><td>532 ft</td></tr>
      <tr><td>Riptide 41</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>569 ft</td></tr>
      <tr><td>Sextant 41</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>606 ft</td></tr>
      <tr><td>Tern 41</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>643 ft</td></tr>
      <tr><td>Albatross 42</td><td>Barge</td><td>Tampa</td><td>1992</td><td>680 ft</td></tr>
      <tr><td>Bluefin 42</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>717 ft</td></tr>
      <tr><td>Cormorant 42</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>754 ft</td></tr>
      <tr><td>Dauntless 42</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>791 ft</td></tr>
      <tr><td>Ember 42</td><td>Tug</td><td>Galveston</td><td>1978</td><td>828 ft</td></tr>
      <tr><td>Fathom 42</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>865 ft</td></tr>
      <tr><td>Gale 42</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>902 ft</td></tr>
      <tr><td>Halyard 42</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>939 ft</td></tr>
      <tr><td>Ironside 42</td><td>Barge</td><td>Tampa</td><td>1964</td><td>76 ft</td></tr>
      <tr><td>Juniper 42</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>113 ft</td></tr>
      <tr><td>Kestrel 42</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>150 ft</td></tr>
      <tr><td>Lodestar 42</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>187 ft</td></tr>
      <tr><td>Mistral 42</td><td>Tug</td><td>Galveston</td><td>2016</td><td>224 ft</td></tr>
      <tr><td>Nautilus 42</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>261 ft</td></tr>
      <tr><td>Osprey 42</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>298 ft</td></tr>
      <tr><td>Pelican 42</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>335 ft</td></tr>
      <tr><td>Quarterdeck 42</td><td>Barge</td><td>Tampa</td><td>2002</td><td>372 ft</td></tr>
      <tr><td>Riptide 42</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>409 ft</td></tr>
      <tr><td>Sextant 42</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>446 ft</td></tr>
      <tr><td>Tern 42</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>483 ft</td></tr>
      <tr><td>Albatross 43</td><td>Tug</td><td>Galveston</td><td>1988</td><td>520 ft</td></tr>
      <tr><td>Bluefin 43</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>557 ft</td></tr>
      <tr><td>Cormorant 43</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>594 ft</td></tr>
      <tr><td>Dauntless 43</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>631 ft</td></tr>
      <tr><td>Ember 43</td><td>Barge</td><td>Tampa</td><td>1974</td><td>668 ft</td></tr>
      <tr><td>Fathom 43</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>705 ft</td></tr>
      <tr><td>Gale 43</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>742 ft</td></tr>
      <tr><td>Halyard 43</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>779 ft</td></tr>
      <tr><td>Ironside 43</td><td>Tug</td><td>Galveston</td><td>1960</td><td>816 ft</td></tr>
      <tr><td>Juniper 43</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>853 ft</td></tr>
      <tr><td>Kestrel 43</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>890 ft</td></tr>
      <tr><td>Lodestar 43</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>927 ft</td></tr>
      <tr><td>Mistral 43</td><td>Barge</td><td>Tampa</td><td>2012</td><td>64 ft</td></tr>
      <tr><td>Nautilus 43</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>101 ft</td></tr>
      <tr><td>Osprey 43</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>138 ft</td></tr>
      <tr><td>Pelican 43</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>175 ft</td></tr>
      <tr><td>Quarterdeck 43</td><td>Tug</td><td>Galveston</td><td>1998</td><td>212 ft</td></tr>
      <tr><td>Riptide 43</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>249 ft</td></tr>
      <tr><td>Sextant 43</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>286 ft</td></tr>
      <tr><td>Tern 43</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>323 ft</td></tr>
      <tr><td>Albatross 44</td><td>Barge</td><td>Tampa</td><td>1984</td><td>360 ft</td></tr>
      <tr><td>Bluefin 44</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>397 ft</td></tr>
      <tr><td>Cormorant 44</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>434 ft</td></tr>
      <tr><td>Dauntless 44</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>471 ft</td></tr>
      <tr><td>Ember 44</td><td>Tug</td><td>Galveston</td><td>1970</td><td>508 ft</td></tr>
      <tr><td>Fathom 44</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>545 ft</td></tr>
      <tr><td>Gale 44</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>582 ft</td></tr>
      <tr><td>Halyard 44</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>619 ft</td></tr>
      <tr><td>Ironside 44</td><td>Barge</td><td>Tampa</td><td>2022</td><td>656 ft</td></tr>
      <tr><td>Juniper 44</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>693 ft</td></tr>
      <tr><td>Kestrel 44</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>730 ft</td></tr>
      <tr><td>Lodestar 44</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>767 ft</td></tr>
      <tr><td>Mistral 44</td><td>Tug</td><td>Galveston</td><td>2008</td><td>804 ft</td></tr>
      <tr><td>Nautilus 44</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>841 ft</td></tr>
      <tr><td>Osprey 44</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>878 ft</td></tr>
      <tr><td>Pelican 44</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>915 ft</td></tr>
      <tr><td>Quarterdeck 44</td><td>Barge</td><td>Tampa</td><td>1994</td><td>52 ft</td></tr>
      <tr><td>Riptide 44</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>89 ft</td></tr>
      <tr><td>Sextant 44</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>126 ft</td></tr>
      <tr><td>Tern 44</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>163 ft</td></tr>
      <tr><td>Albatross 45</td><td>Tug</td><td>Galveston</td><td>1980</td><td>200 ft</td></tr>
      <tr><td>Bluefin 45</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>237 ft</td></tr>
      <tr><td>Cormorant 45</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>274 ft</td></tr>
      <tr><td>Dauntless 45</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>311 ft</td></tr>
      <tr><td>Ember 45</td><td>Barge</td><td>Tampa</td><td>1966</td><td>348 ft</td></tr>
      <tr><td>Fathom 45</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>385 ft</td></tr>
      <tr><td>Gale 45</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>422 ft</td></tr>
      <tr><td>Halyard 45</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>459 ft</td></tr>
      <tr><td>Ironside 45</td><td>Tug</td><td>Galveston</td><td>2018</td><td>496 ft</td></tr>
      <tr><td>Juniper 45</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>533 ft</td></tr>
      <tr><td>Kestrel 45</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>570 ft</td></tr>
      <tr><td>Lodestar 45</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>607 ft</td></tr>
      <tr><td>Mistral 45</td><td>Barge</td><td>Tampa</td><td>2004</td><td>644 ft</td></tr>
      <tr><td>Nautilus 45</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>681 ft</td></tr>
      <tr><td>Osprey 45</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>718 ft</td></tr>
      <tr><td>Pelican 45</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>755 ft</td></tr>
      <tr><td>Quarterdeck 45</td><td>Tug</td><td>Galveston</td><td>1990</td><td>792 ft</td></tr>
      <tr><td>Riptide 45</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>829 ft</td></tr>
      <tr><td>Sextant 45</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>866 ft</td></tr>
      <tr><td>Tern 45</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>903 ft</td></tr>
      <tr><td>Albatross 46</td><td>Barge</td><td>Tampa</td><td>1976</td><td>40 ft</td></tr>
      <tr><td>Bluefin 46</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>77 ft</td></tr>
      <tr><td>Cormorant 46</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>114 ft</td></tr>
      <tr><td>Dauntless 46</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>151 ft</td></tr>
      <tr><td>Ember 46</td><td>Tug</td><td>Galveston</td><td>1962</td><td>188 ft</td></tr>
      <tr><td>Fathom 46</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>225 ft</td></tr>
      <tr><td>Gale 46</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>262 ft</td></tr>
      <tr><td>Halyard 46</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>299 ft</td></tr>
      <tr><td>Ironside 46</td><td>Barge</td><td>Tampa</td><td>2014</td><td>336 ft</td></tr>
      <tr><td>Juniper 46</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>373 ft</td></tr>
      <tr><td>Kestrel 46</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>410 ft</td></tr>
      <tr><td>Lodestar 46</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>447 ft</td></tr>
      <tr><td>Mistral 46</td><td>Tug</td><td>Galveston</td><td>2000</td><td>484 ft</td></tr>
      <tr><td>Nautilus 46</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>521 ft</td></tr>
      <tr><td>Osprey 46</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>558 ft</td></tr>
      <tr><td>Pelican 46</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>595 ft</td></tr>
      <tr><td>Quarterdeck 46</td><td>Barge</td><td>Tampa</td><td>1986</td><td>632 ft</td></tr>
      <tr><td>Riptide 46</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>669 ft</td></tr>
      <tr><td>Sextant 46</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>706 ft</td></tr>
      <tr><td>Tern 46</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>743 ft</td></tr>
      <tr><td>Albatross 47</td><td>Tug</td><td>Galveston</td><td>1972</td><td>780 ft</td></tr>
      <tr><td>Bluefin 47</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>817 ft</td></tr>
      <tr><td>Cormorant 47</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>854 ft</td></tr>
      <tr><td>Dauntless 47</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>891 ft</td></tr>
      <tr><td>Ember 47</td><td>Barge</td><td>Tampa</td><td>1958</td><td>928 ft</td></tr>
      <tr><td>Fathom 47</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>65 ft</td></tr>
      <tr><td>Gale 47</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>102 ft</td></tr>
      <tr><td>Halyard 47</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>139 ft</td></tr>
      <tr><td>Ironside 47</td><td>Tug</td><td>Galveston</td><td>2010</td><td>176 ft</td></tr>
      <tr><td>Juniper 47</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>213 ft</td></tr>
      <tr><td>Kestrel 47</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>250 ft</td></tr>
      <tr><td>Lodestar 47</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>287 ft</td></tr>
      <tr><td>Mistral 47</td><td>Barge</td><td>Tampa</td><td>1996</td><td>324 ft</td></tr>
      <tr><td>Nautilus 47</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>361 ft</td></tr>
      <tr><td>Osprey 47</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>398 ft</td></tr>
      <tr><td>Pelican 47</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>435 ft</td></tr>
      <tr><td>Quarterdeck 47</td><td>Tug</td><td>Galveston</td><td>1982</td><td>472 ft</td></tr>
      <tr><td>Riptide 47</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>509 ft</td></tr>
      <tr><td>Sextant 47</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>546 ft</td></tr>
      <tr><td>Tern 47</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>583 ft</td></tr>
      <tr><td>Albatross 48</td><td>Barge</td><td>Tampa</td><td>1968</td><td>620 ft</td></tr>
      <tr><td>Bluefin 48</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>657 ft</td></tr>
      <tr><td>Cormorant 48</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>694 ft</td></tr>
      <tr><td>Dauntless 48</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>731 ft</td></tr>
      <tr><td>Ember 48</td><td>Tug</td><td>Galveston</td><td>2020</td><td>768 ft</td></tr>
      <tr><td>Fathom 48</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>805 ft</td></tr>
      <tr><td>Gale 48</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>842 ft</td></tr>
      <tr><td>Halyard 48</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>879 ft</td></tr>
      <tr><td>Ironside 48</td><td>Barge</td><td>Tampa</td><td>2006</td><td>916 ft</td></tr>
      <tr><td>Juniper 48</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>53 ft</td></tr>
      <tr><td>Kestrel 48</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>90 ft</td></tr>
      <tr><td>Lodestar 48</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>127 ft</td></tr>
      <tr><td>Mistral 48</td><td>Tug</td><td>Galveston</td><td>1992</td><td>164 ft</td></tr>
      <tr><td>Nautilus 48</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>201 ft</td></tr>
      <tr><td>Osprey 48</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>238 ft</td></tr>
      <tr><td>Pelican 48</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>275 ft</td></tr>
      <tr><td>Quarterdeck 48</td><td>Barge</td><td>Tampa</td><td>1978</td><td>312 ft</td></tr>
      <tr><td>Riptide 48</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>349 ft</td></tr>
      <tr><td>Sextant 48</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>386 ft</td></tr>
      <tr><td>Tern 48</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>423 ft</td></tr>
      <tr><td>Albatross 49</td><td>Tug</td><td>Galveston</td><td>1964</td><td>460 ft</td></tr>
      <tr><td>Bluefin 49</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>497 ft</td></tr>
      <tr><td>Cormorant 49</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>534 ft</td></tr>
      <tr><td>Dauntless 49</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>571 ft</td></tr>
      <tr><td>Ember 49</td><td>Barge</td><td>Tampa</td><td>2016</td><td>608 ft</td></tr>
      <tr><td>Fathom 49</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>645 ft</td></tr>
      <tr><td>Gale 49</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>682 ft</td></tr>
      <tr><td>Halyard 49</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>719 ft</td></tr>
      <tr><td>Ironside 49</td><td>Tug</td><td>Galveston</td><td>2002</td><td>756 ft</td></tr>
      <tr><td>Juniper 49</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>793 ft</td></tr>
      <tr><td>Kestrel 49</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>830 ft</td></tr>
      <tr><td>Lodestar 49</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>867 ft</td></tr>
      <tr><td>Mistral 49</td><td>Barge</td><td>Tampa</td><td>1988</td><td>904 ft</td></tr>
      <tr><td>Nautilus 49</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>41 ft</td></tr>
      <tr><td>Osprey 49</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>78 ft</td></tr>
      <tr><td>Pelican 49</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>115 ft</td></tr>
      <tr><td>Quarterdeck 49</td><td>Tug</td><td>Galveston</td><td>1974</td><td>152 ft</td></tr>
      <tr><td>Riptide 49</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>189 ft</td></tr>
      <tr><td>Sextant 49</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>226 ft</td></tr>
      <tr><td>Tern 49</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>263 ft</td></tr>
      <tr><td>Albatross 50</td><td>Barge</td><td>Tampa</td><td>1960</td><td>300 ft</td></tr>
      <tr><td>Bluefin 50</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>337 ft</td></tr>
      <tr><td>Cormorant 50</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>374 ft</td></tr>
      <tr><td>Dauntless 50</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>411 ft</td></tr>
      <tr><td>Ember 50</td><td>Tug</td><td>Galveston</td><td>2012</td><td>448 ft</td></tr>
      <tr><td>Fathom 50</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>485 ft</td></tr>
      <tr><td>Gale 50</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>522 ft</td></tr>
      <tr><td>Halyard 50</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>559 ft</td></tr>
      <tr><td>Ironside 50</td><td>Barge</td><td>Tampa</td><td>1998</td><td>596 ft</td></tr>
      <tr><td>Juniper 50</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>633 ft</td></tr>
      <tr><td>Kestrel 50</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>670 ft</td></tr>
      <tr><td>Lodestar 50</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>707 ft</td></tr>
      <tr><td>Mistral 50</td><td>Tug</td><td>Galveston</td><td>1984</td><td>744 ft</td></tr>
      <tr><td>Nautilus 50</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>781 ft</td></tr>
      <tr><td>Osprey 50</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>818 ft</td></tr>
      <tr><td>Pelican 50</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>855 ft</td></tr>
      <tr><td>Quarterdeck 50</td><td>Barge</td><td>Tampa</td><td>1970</td><td>892 ft</td></tr>
      <tr><td>Riptide 50</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>929 ft</td></tr>
      <tr><td>Sextant 50</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>66 ft</td></tr>
      <tr><td>Tern 50</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>103 ft</td></tr>
      <tr><td>Albatross 51</td><td>Tug</td><td>Galveston</td><td>2022</td><td>140 ft</td></tr>
      <tr><td>Bluefin 51</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>177 ft</td></tr>
      <tr><td>Cormorant 51</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>214 ft</td></tr>
      <tr><td>Dauntless 51</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>251 ft</td></tr>
      <tr><td>Ember 51</td><td>Barge</td><td>Tampa</td><td>2008</td><td>288 ft</td></tr>
      <tr><td>Fathom 51</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>325 ft</td></tr>
      <tr><td>Gale 51</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>362 ft</td></tr>
      <tr><td>Halyard 51</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>399 ft</td></tr>
      <tr><td>Ironside 51</td><td>Tug</td><td>Galveston</td><td>1994</td><td>436 ft</td></tr>
      <tr><td>Juniper 51</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>473 ft</td></tr>
      <tr><td>Kestrel 51</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>510 ft</td></tr>
      <tr><td>Lodestar 51</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>547 ft</td></tr>
      <tr><td>Mistral 51</td><td>Barge</td><td>Tampa</td><td>1980</td><td>584 ft</td></tr>
      <tr><td>Nautilus 51</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>621 ft</td></tr>
      <tr><td>Osprey 51</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>658 ft</td></tr>
      <tr><td>Pelican 51</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>695 ft</td></tr>
      <tr><td>Quarterdeck 51</td><td>Tug</td><td>Galveston</td><td>1966</td><td>732 ft</td></tr>
      <tr><td>Riptide 51</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>769 ft</td></tr>
      <tr><td>Sextant 51</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>806 ft</td></tr>
      <tr><td>Tern 51</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>843 ft</td></tr>
      <tr><td>Albatross 52</td><td>Barge</td><td>Tampa</td><td>2018</td><td>880 ft</td></tr>
      <tr><td>Bluefin 52</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>917 ft</td></tr>
      <tr><td>Cormorant 52</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>54 ft</td></tr>
      <tr><td>Dauntless 52</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>91 ft</td></tr>
      <tr><td>Ember 52</td><td>Tug</td><td>Galveston</td><td>2004</td><td>128 ft</td></tr>
      <tr><td>Fathom 52</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>165 ft</td></tr>
      <tr><td>Gale 52</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>202 ft</td></tr>
      <tr><td>Halyard 52</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>239 ft</td></tr>
      <tr><td>Ironside 52</td><td>Barge</td><td>Tampa</td><td>1990</td><td>276 ft</td></tr>
      <tr><td>Juniper 52</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>313 ft</td></tr>
      <tr><td>Kestrel 52</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>350 ft</td></tr>
      <tr><td>Lodestar 52</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>387 ft</td></tr>
      <tr><td>Mistral 52</td><td>Tug</td><td>Galveston</td><td>1976</td><td>424 ft</td></tr>
      <tr><td>Nautilus 52</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>461 ft</td></tr>
      <tr><td>Osprey 52</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>498 ft</td></tr>
      <tr><td>Pelican 52</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>535 ft</td></tr>
      <tr><td>Quarterdeck 52</td><td>Barge</td><td>Tampa</td><td>1962</td><td>572 ft</td></tr>
      <tr><td>Riptide 52</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>609 ft</td></tr>
      <tr><td>Sextant 52</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>646 ft</td></tr>
      <tr><td>Tern 52</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>683 ft</td></tr>
      <tr><td>Albatross 53</td><td>Tug</td><td>Galveston</td><td>2014</td><td>720 ft</td></tr>
      <tr><td>Bluefin 53</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>757 ft</td></tr>
      <tr><td>Cormorant 53</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>794 ft</td></tr>
      <tr><td>Dauntless 53</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>831 ft</td></tr>
      <tr><td>Ember 53</td><td>Barge</td><td>Tampa</td><td>2000</td><td>868 ft</td></tr>
      <tr><td>Fathom 53</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>905 ft</td></tr>
      <tr><td>Gale 53</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>42 ft</td></tr>
      <tr><td>Halyard 53</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>79 ft</td></tr>
      <tr><td>Ironside 53</td><td>Tug</td><td>Galveston</td><td>1986</td><td>116 ft</td></tr>
      <tr><td>Juniper 53</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>153 ft</td></tr>
      <tr><td>Kestrel 53</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>190 ft</td></tr>
      <tr><td>Lodestar 53</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>227 ft</td></tr>
      <tr><td>Mistral 53</td><td>Barge</td><td>Tampa</td><td>1972</td><td>264 ft</td></tr>
      <tr><td>Nautilus 53</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>301 ft</td></tr>
      <tr><td>Osprey 53</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>338 ft</td></tr>
      <tr><td>Pelican 53</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>375 ft</td></tr>
      <tr><td>Quarterdeck 53</td><td>Tug</td><td>Galveston</td><td>1958</td><td>412 ft</td></tr>
      <tr><td>Riptide 53</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>449 ft</td></tr>
      <tr><td>Sextant 53</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>486 ft</td></tr>
      <tr><td>Tern 53</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>523 ft</td></tr>
      <tr><td>Albatross 54</td><td>Barge</td><td>Tampa</td><td>2010</td><td>560 ft</td></tr>
      <tr><td>Bluefin 54</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>597 ft</td></tr>
      <tr><td>Cormorant 54</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>634 ft</td></tr>
      <tr><td>Dauntless 54</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>671 ft</td></tr>
      <tr><td>Ember 54</td><td>Tug</td><td>Galveston</td><td>1996</td><td>708 ft</td></tr>
      <tr><td>Fathom 54</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>745 ft</td></tr>
      <tr><td>Gale 54</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>782 ft</td></tr>
      <tr><td>Halyard 54</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>819 ft</td></tr>
      <tr><td>Ironside 54</td><td>Barge</td><td>Tampa</td><td>1982</td><td>856 ft</td></tr>
      <tr><td>Juniper 54</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>893 ft</td></tr>
      <tr><td>Kestrel 54</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>930 ft</td></tr>
      <tr><td>Lodestar 54</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>67 ft</td></tr>
      <tr><td>Mistral 54</td><td>Tug</td><td>Galveston</td><td>1968</td><td>104 ft</td></tr>
      <tr><td>Nautilus 54</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>141 ft</td></tr>
      <tr><td>Osprey 54</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>178 ft</td></tr>
      <tr><td>Pelican 54</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>215 ft</td></tr>
      <tr><td>Quarterdeck 54</td><td>Barge</td><td>Tampa</td><td>2020</td><td>252 ft</td></tr>
      <tr><td>Riptide 54</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>289 ft</td></tr>
      <tr><td>Sextant 54</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>326 ft</td></tr>
      <tr><td>Tern 54</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>363 ft</td></tr>
      <tr><td>Albatross 55</td><td>Tug</td><td>Galveston</td><td>2006</td><td>400 ft</td></tr>
      <tr><td>Bluefin 55</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>437 ft</td></tr>
      <tr><td>Cormorant 55</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>474 ft</td></tr>
      <tr><td>Dauntless 55</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>511 ft</td></tr>
      <tr><td>Ember 55</td><td>Barge</td><td>Tampa</td><td>1992</td><td>548 ft</td></tr>
      <tr><td>Fathom 55</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>585 ft</td></tr>
      <tr><td>Gale 55</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>622 ft</td></tr>
      <tr><td>Halyard 55</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>659 ft</td></tr>
      <tr><td>Ironside 55</td><td>Tug</td><td>Galveston</td><td>1978</td><td>696 ft</td></tr>
      <tr><td>Juniper 55</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>733 ft</td></tr>
      <tr><td>Kestrel 55</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>770 ft</td></tr>
      <tr><td>Lodestar 55</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>807 ft</td></tr>
      <tr><td>Mistral 55</td><td>Barge</td><td>Tampa</td><td>1964</td><td>844 ft</td></tr>
      <tr><td>Nautilus 55</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>881 ft</td></tr>
      <tr><td>Osprey 55</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>918 ft</td></tr>
      <tr><td>Pelican 55</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>55 ft</td></tr>
      <tr><td>Quarterdeck 55</td><td>Tug</td><td>Galveston</td><td>2016</td><td>92 ft</td></tr>
      <tr><td>Riptide 55</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>129 ft</td></tr>
      <tr><td>Sextant 55</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>166 ft</td></tr>
      <tr><td>Tern 55</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>203 ft</td></tr>
      <tr><td>Albatross 56</td><td>Barge</td><td>Tampa</td><td>2002</td><td>240 ft</td></tr>
      <tr><td>Bluefin 56</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>277 ft</td></tr>
      <tr><td>Cormorant 56</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>314 ft</td></tr>
      <tr><td>Dauntless 56</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>351 ft</td></tr>
      <tr><td>Ember 56</td><td>Tug</td><td>Galveston</td><td>1988</td><td>388 ft</td></tr>
      <tr><td>Fathom 56</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>425 ft</td></tr>
      <tr><td>Gale 56</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>462 ft</td></tr>
      <tr><td>Halyard 56</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>499 ft</td></tr>
      <tr><td>Ironside 56</td><td>Barge</td><td>Tampa</td><td>1974</td><td>536 ft</td></tr>
      <tr><td>Juniper 56</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>573 ft</td></tr>
      <tr><td>Kestrel 56</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>610 ft</td></tr>
      <tr><td>Lodestar 56</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>647 ft</td></tr>
      <tr><td>Mistral 56</td><td>Tug</td><td>Galveston</td><td>1960</td><td>684 ft</td></tr>
      <tr><td>Nautilus 56</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>721 ft</td></tr>
      <tr><td>Osprey 56</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>758 ft</td></tr>
      <tr><td>Pelican 56</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>795 ft</td></tr>
      <tr><td>Quarterdeck 56</td><td>Barge</td><td>Tampa</td><td>2012</td><td>832 ft</td></tr>
      <tr><td>Riptide 56</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>869 ft</td></tr>
      <tr><td>Sextant 56</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>906 ft</td></tr>
      <tr><td>Tern 56</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>43 ft</td></tr>
      <tr><td>Albatross 57</td><td>Tug</td><td>Galveston</td><td>1998</td><td>80 ft</td></tr>
      <tr><td>Bluefin 57</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>117 ft</td></tr>
      <tr><td>Cormorant 57</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>154 ft</td></tr>
      <tr><td>Dauntless 57</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>191 ft</td></tr>
      <tr><td>Ember 57</td><td>Barge</td><td>Tampa</td><td>1984</td><td>228 ft</td></tr>
      <tr><td>Fathom 57</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>265 ft</td></tr>
      <tr><td>Gale 57</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>302 ft</td></tr>
      <tr><td>Halyard 57</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>339 ft</td></tr>
      <tr><td>Ironside 57</td><td>Tug</td><td>Galveston</td><td>1970</td><td>376 ft</td></tr>
      <tr><td>Juniper 57</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>413 ft</td></tr>
      <tr><td>Kestrel 57</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>450 ft</td></tr>
      <tr><td>Lodestar 57</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>487 ft</td></tr>
      <tr><td>Mistral 57</td><td>Barge</td><td>Tampa</td><td>2022</td><td>524 ft</td></tr>
      <tr><td>Nautilus 57</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>561 ft</td></tr>
      <tr><td>Osprey 57</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>598 ft</td></tr>
      <tr><td>Pelican 57</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>635 ft</td></tr>
      <tr><td>Quarterdeck 57</td><td>Tug</td><td>Galveston</td><td>2008</td><td>672 ft</td></tr>
      <tr><td>Riptide 57</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>709 ft</td></tr>
      <tr><td>Sextant 57</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>746 ft</td></tr>
      <tr><td>Tern 57</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>783 ft</td></tr>
      <tr><td>Albatross 58</td><td>Barge</td><td>Tampa</td><td>1994</td><td>820 ft</td></tr>
      <tr><td>Bluefin 58</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>857 ft</td></tr>
      <tr><td>Cormorant 58</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>894 ft</td></tr>
      <tr><td>Dauntless 58</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>931 ft</td></tr>
      <tr><td>Ember 58</td><td>Tug</td><td>Galveston</td><td>1980</td><td>68 ft</td></tr>
      <tr><td>Fathom 58</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>105 ft</td></tr>
      <tr><td>Gale 58</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>142 ft</td></tr>
      <tr><td>Halyard 58</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>179 ft</td></tr>
      <tr><td>Ironside 58</td><td>Barge</td><td>Tampa</td><td>1966</td><td>216 ft</td></tr>
      <tr><td>Juniper 58</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>253 ft</td></tr>
      <tr><td>Kestrel 58</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>290 ft</td></tr>
      <tr><td>Lodestar 58</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>327 ft</td></tr>
      <tr><td>Mistral 58</td><td>Tug</td><td>Galveston</td><td>2018</td><td>364 ft</td></tr>
      <tr><td>Nautilus 58</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>401 ft</td></tr>
      <tr><td>Osprey 58</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>438 ft</td></tr>
      <tr><td>Pelican 58</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>475 ft</td></tr>
      <tr><td>Quarterdeck 58</td><td>Barge</td><td>Tampa</td><td>2004</td><td>512 ft</td></tr>
      <tr><td>Riptide 58</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>549 ft</td></tr>
      <tr><td>Sextant 58</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>586 ft</td></tr>
      <tr><td>Tern 58</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>623 ft</td></tr>
      <tr><td>Albatross 59</td><td>Tug</td><td>Galveston</td><td>1990</td><td>660 ft</td></tr>
      <tr><td>Bluefin 59</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>697 ft</td></tr>
      <tr><td>Cormorant 59</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>734 ft</td></tr>
      <tr><td>Dauntless 59</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>771 ft</td></tr>
      <tr><td>Ember 59</td><td>Barge</td><td>Tampa</td><td>1976</td><td>808 ft</td></tr>
      <tr><td>Fathom 59</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>845 ft</td></tr>
      <tr><td>Gale 59</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>882 ft</td></tr>
      <tr><td>Halyard 59</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>919 ft</td></tr>
      <tr><td>Ironside 59</td><td>Tug</td><td>Galveston</td><td>1962</td><td>56 ft</td></tr>
      <tr><td>Juniper 59</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>93 ft</td></tr>
      <tr><td>Kestrel 59</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>130 ft</td></tr>
      <tr><td>Lodestar 59</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>167 ft</td></tr>
      <tr><td>Mistral 59</td><td>Barge</td><td>Tampa</td><td>2014</td><td>204 ft</td></tr>
      <tr><td>Nautilus 59</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>241 ft</td></tr>
      <tr><td>Osprey 59</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>278 ft</td></tr>
      <tr><td>Pelican 59</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>315 ft</td></tr>
      <tr><td>Quarterdeck 59</td><td>Tug</td><td>Galveston</td><td>2000</td><td>352 ft</td></tr>
      <tr><td>Riptide 59</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>389 ft</td></tr>
      <tr><td>Sextant 59</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>426 ft</td></tr>
      <tr><td>Tern 59</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>463 ft</td></tr>
      <tr><td>Albatross 60</td><td>Barge</td><td>Tampa</td><td>1986</td><td>500 ft</td></tr>
      <tr><td>Bluefin 60</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>537 ft</td></tr>
      <tr><td>Cormorant 60</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>574 ft</td></tr>
      <tr><td>Dauntless 60</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>611 ft</td></tr>
      <tr><td>Ember 60</td><td>Tug</td><td>Galveston</td><td>1972</td><td>648 ft</td></tr>
      <tr><td>Fathom 60</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>685 ft</td></tr>
      <tr><td>Gale 60</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>722 ft</td></tr>
      <tr><td>Halyard 60</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>759 ft</td></tr>
      <tr><td>Ironside 60</td><td>Barge</td><td>Tampa</td><td>1958</td><td>796 ft</td></tr>
      <tr><td>Juniper 60</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>833 ft</td></tr>
      <tr><td>Kestrel 60</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>870 ft</td></tr>
      <tr><td>Lodestar 60</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>907 ft</td></tr>
      <tr><td>Mistral 60</td><td>Tug</td><td>Galveston</td><td>2010</td><td>44 ft</td></tr>
      <tr><td>Nautilus 60</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>81 ft</td></tr>
      <tr><td>Osprey 60</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>118 ft</td></tr>
      <tr><td>Pelican 60</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>155 ft</td></tr>
      <tr><td>Quarterdeck 60</td><td>Barge</td><td>Tampa</td><td>1996</td><td>192 ft</td></tr>
      <tr><td>Riptide 60</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>229 ft</td></tr>
      <tr><td>Sextant 60</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>266 ft</td></tr>
      <tr><td>Tern 60</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>303 ft</td></tr>
      <tr><td>Albatross 61</td><td>Tug</td><td>Galveston</td><td>1982</td><td>340 ft</td></tr>
      <tr><td>Bluefin 61</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>377 ft</td></tr>
      <tr><td>Cormorant 61</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>414 ft</td></tr>
      <tr><td>Dauntless 61</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>451 ft</td></tr>
      <tr><td>Ember 61</td><td>Barge</td><td>Tampa</td><td>1968</td><td>488 ft</td></tr>
      <tr><td>Fathom 61</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>525 ft</td></tr>
      <tr><td>Gale 61</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>562 ft</td></tr>
      <tr><td>Halyard 61</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>599 ft</td></tr>
      <tr><td>Ironside 61</td><td>Tug</td><td>Galveston</td><td>2020</td><td>636 ft</td></tr>
      <tr><td>Juniper 61</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>673 ft</td></tr>
      <tr><td>Kestrel 61</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>710 ft</td></tr>
      <tr><td>Lodestar 61</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>747 ft</td></tr>
      <tr><td>Mistral 61</td><td>Barge</td><td>Tampa</td><td>2006</td><td>784 ft</td></tr>
      <tr><td>Nautilus 61</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>821 ft</td></tr>
      <tr><td>Osprey 61</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>858 ft</td></tr>
      <tr><td>Pelican 61</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>895 ft</td></tr>
      <tr><td>Quarterdeck 61</td><td>Tug</td><td>Galveston</td><td>1992</td><td>932 ft</td></tr>
      <tr><td>Riptide 61</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>69 ft</td></tr>
      <tr><td>Sextant 61</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>106 ft</td></tr>
      <tr><td>Tern 61</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>143 ft</td></tr>
      <tr><td>Albatross 62</td><td>Barge</td><td>Tampa</td><td>1978</td><td>180 ft</td></tr>
      <tr><td>Bluefin 62</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>217 ft</td></tr>
      <tr><td>Cormorant 62</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>254 ft</td></tr>
      <tr><td>Dauntless 62</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>291 ft</td></tr>
      <tr><td>Ember 62</td><td>Tug</td><td>Galveston</td><td>1964</td><td>328 ft</td></tr>
      <tr><td>Fathom 62</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>365 ft</td></tr>
      <tr><td>Gale 62</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>402 ft</td></tr>
      <tr><td>Halyard 62</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>439 ft</td></tr>
      <tr><td>Ironside 62</td><td>Barge</td><td>Tampa</td><td>2016</td><td>476 ft</td></tr>
      <tr><td>Juniper 62</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>513 ft</td></tr>
      <tr><td>Kestrel 62</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>550 ft</td></tr>
      <tr><td>Lodestar 62</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>587 ft</td></tr>
      <tr><td>Mistral 62</td><td>Tug</td><td>Galveston</td><td>2002</td><td>624 ft</td></tr>
      <tr><td>Nautilus 62</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>661 ft</td></tr>
      <tr><td>Osprey 62</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>698 ft</td></tr>
      <tr><td>Pelican 62</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>735 ft</td></tr>
      <tr><td>Quarterdeck 62</td><td>Barge</td><td>Tampa</td><td>1988</td><td>772 ft</td></tr>
      <tr><td>Riptide 62</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>809 ft</td></tr>
      <tr><td>Sextant 62</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>846 ft</td></tr>
      <tr><td>Tern 62</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>883 ft</td></tr>
      <tr><td>Albatross 63</td><td>Tug</td><td>Galveston</td><td>1974</td><td>920 ft</td></tr>
      <tr><td>Bluefin 63</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>57 ft</td></tr>
      <tr><td>Cormorant 63</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>94 ft</td></tr>
      <tr><td>Dauntless 63</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>131 ft</td></tr>
      <tr><td>Ember 63</td><td>Barge</td><td>Tampa</td><td>1960</td><td>168 ft</td></tr>
      <tr><td>Fathom 63</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>205 ft</td></tr>
      <tr><td>Gale 63</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>242 ft</td></tr>
      <tr><td>Halyard 63</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>279 ft</td></tr>
      <tr><td>Ironside 63</td><td>Tug</td><td>Galveston</td><td>2012</td><td>316 ft</td></tr>
      <tr><td>Juniper 63</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>353 ft</td></tr>
      <tr><td>Kestrel 63</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>390 ft</td></tr>
      <tr><td>Lodestar 63</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>427 ft</td></tr>
      <tr><td>Mistral 63</td><td>Barge</td><td>Tampa</td><td>1998</td><td>464 ft</td></tr>
      <tr><td>Nautilus 63</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>501 ft</td></tr>
      <tr><td>Osprey 63</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>538 ft</td></tr>
      <tr><td>Pelican 63</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>575 ft</td></tr>
      <tr><td>Quarterdeck 63</td><td>Tug</td><td>Galveston</td><td>1984</td><td>612 ft</td></tr>
      <tr><td>Riptide 63</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>649 ft</td></tr>
      <tr><td>Sextant 63</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>686 ft</td></tr>
      <tr><td>Tern 63</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>723 ft</td></tr>
      <tr><td>Albatross 64</td><td>Barge</td><td>Tampa</td><td>1970</td><td>760 ft</td></tr>
      <tr><td>Bluefin 64</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>797 ft</td></tr>
      <tr><td>Cormorant 64</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>834 ft</td></tr>
      <tr><td>Dauntless 64</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>871 ft</td></tr>
      <tr><td>Ember 64</td><td>Tug</td><td>Galveston</td><td>2022</td><td>908 ft</td></tr>
      <tr><td>Fathom 64</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>45 ft</td></tr>
      <tr><td>Gale 64</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>82 ft</td></tr>
      <tr><td>Halyard 64</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>119 ft</td></tr>
      <tr><td>Ironside 64</td><td>Barge</td><td>Tampa</td><td>2008</td><td>156 ft</td></tr>
      <tr><td>Juniper 64</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>193 ft</td></tr>
      <tr><td>Kestrel 64</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>230 ft</td></tr>
      <tr><td>Lodestar 64</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>267 ft</td></tr>
      <tr><td>Mistral 64</td><td>Tug</td><td>Galveston</td><td>1994</td><td>304 ft</td></tr>
      <tr><td>Nautilus 64</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>341 ft</td></tr>
      <tr><td>Osprey 64</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>378 ft</td></tr>
      <tr><td>Pelican 64</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>415 ft</td></tr>
      <tr><td>Quarterdeck 64</td><td>Barge</td><td>Tampa</td><td>1980</td><td>452 ft</td></tr>
      <tr><td>Riptide 64</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>489 ft</td></tr>
      <tr><td>Sextant 64</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>526 ft</td></tr>
      <tr><td>Tern 64</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>563 ft</td></tr>
      <tr><td>Albatross 65</td><td>Tug</td><td>Galveston</td><td>1966</td><td>600 ft</td></tr>
      <tr><td>Bluefin 65</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>637 ft</td></tr>
      <tr><td>Cormorant 65</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>674 ft</td></tr>
      <tr><td>Dauntless 65</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>711 ft</td></tr>
      <tr><td>Ember 65</td><td>Barge</td><td>Tampa</td><td>2018</td><td>748 ft</td></tr>
      <tr><td>Fathom 65</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>785 ft</td></tr>
      <tr><td>Gale 65</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>822 ft</td></tr>
      <tr><td>Halyard 65</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>859 ft</td></tr>
      <tr><td>Ironside 65</td><td>Tug</td><td>Galveston</td><td>2004</td><td>896 ft</td></tr>
      <tr><td>Juniper 65</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>933 ft</td></tr>
      <tr><td>Kestrel 65</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>70 ft</td></tr>
      <tr><td>Lodestar 65</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>107 ft</td></tr>
      <tr><td>Mistral 65</td><td>Barge</td><td>Tampa</td><td>1990</td><td>144 ft</td></tr>
      <tr><td>Nautilus 65</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>181 ft</td></tr>
      <tr><td>Osprey 65</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>218 ft</td></tr>
      <tr><td>Pelican 65</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>255 ft</td></tr>
      <tr><td>Quarterdeck 65</td><td>Tug</td><td>Galveston</td><td>1976</td><td>292 ft</td></tr>
      <tr><td>Riptide 65</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>329 ft</td></tr>
      <tr><td>Sextant 65</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>366 ft</td></tr>
      <tr><td>Tern 65</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>403 ft</td></tr>
      <tr><td>Albatross 66</td><td>Barge</td><td>Tampa</td><td>1962</td><td>440 ft</td></tr>
      <tr><td>Bluefin 66</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>477 ft</td></tr>
      <tr><td>Cormorant 66</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>514 ft</td></tr>
      <tr><td>Dauntless 66</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>551 ft</td></tr>
      <tr><td>Ember 66</td><td>Tug</td><td>Galveston</td><td>2014</td><td>588 ft</td></tr>
      <tr><td>Fathom 66</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>625 ft</td></tr>
      <tr><td>Gale 66</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>662 ft</td></tr>
      <tr><td>Halyard 66</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>699 ft</td></tr>
      <tr><td>Ironside 66</td><td>Barge</td><td>Tampa</td><td>2000</td><td>736 ft</td></tr>
      <tr><td>Juniper 66</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>773 ft</td></tr>
      <tr><td>Kestrel 66</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>810 ft</td></tr>
      <tr><td>Lodestar 66</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>847 ft</td></tr>
      <tr><td>Mistral 66</td><td>Tug</td><td>Galveston</td><td>1986</td><td>884 ft</td></tr>
      <tr><td>Nautilus 66</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>921 ft</td></tr>
      <tr><td>Osprey 66</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>58 ft</td></tr>
      <tr><td>Pelican 66</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>95 ft</td></tr>
      <tr><td>Quarterdeck 66</td><td>Barge</td><td>Tampa</td><td>1972</td><td>132 ft</td></tr>
      <tr><td>Riptide 66</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>169 ft</td></tr>
      <tr><td>Sextant 66</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>206 ft</td></tr>
      <tr><td>Tern 66</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>243 ft</td></tr>
      <tr><td>Albatross 67</td><td>Tug</td><td>Galveston</td><td>1958</td><td>280 ft</td></tr>
      <tr><td>Bluefin 67</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>317 ft</td></tr>
      <tr><td>Cormorant 67</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>354 ft</td></tr>
      <tr><td>Dauntless 67</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>391 ft</td></tr>
      <tr><td>Ember 67</td><td>Barge</td><td>Tampa</td><td>2010</td><td>428 ft</td></tr>
      <tr><td>Fathom 67</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>465 ft</td></tr>
      <tr><td>Gale 67</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>502 ft</td></tr>
      <tr><td>Halyard 67</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>539 ft</td></tr>
      <tr><td>Ironside 67</td><td>Tug</td><td>Galveston</td><td>1996</td><td>576 ft</td></tr>
      <tr><td>Juniper 67</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>613 ft</td></tr>
      <tr><td>Kestrel 67</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>650 ft</td></tr>
      <tr><td>Lodestar 67</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>687 ft</td></tr>
      <tr><td>Mistral 67</td><td>Barge</td><td>Tampa</td><td>1982</td><td>724 ft</td></tr>
      <tr><td>Nautilus 67</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>761 ft</td></tr>
      <tr><td>Osprey 67</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>798 ft</td></tr>
      <tr><td>Pelican 67</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>835 ft</td></tr>
      <tr><td>Quarterdeck 67</td><td>Tug</td><td>Galveston</td><td>1968</td><td>872 ft</td></tr>
      <tr><td>Riptide 67</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>909 ft</td></tr>
      <tr><td>Sextant 67</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>46 ft</td></tr>
      <tr><td>Tern 67</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>83 ft</td></tr>
      <tr><td>Albatross 68</td><td>Barge</td><td>Tampa</td><td>2020</td><td>120 ft</td></tr>
      <tr><td>Bluefin 68</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>157 ft</td></tr>
      <tr><td>Cormorant 68</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>194 ft</td></tr>
      <tr><td>Dauntless 68</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>231 ft</td></tr>
      <tr><td>Ember 68</td><td>Tug</td><td>Galveston</td><td>2006</td><td>268 ft</td></tr>
      <tr><td>Fathom 68</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>305 ft</td></tr>
      <tr><td>Gale 68</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>342 ft</td></tr>
      <tr><td>Halyard 68</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>379 ft</td></tr>
      <tr><td>Ironside 68</td><td>Barge</td><td>Tampa</td><td>1992</td><td>416 ft</td></tr>
      <tr><td>Juniper 68</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>453 ft</td></tr>
      <tr><td>Kestrel 68</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>490 ft</td></tr>
      <tr><td>Lodestar 68</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>527 ft</td></tr>
      <tr><td>Mistral 68</td><td>Tug</td><td>Galveston</td><td>1978</td><td>564 ft</td></tr>
      <tr><td>Nautilus 68</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>601 ft</td></tr>
      <tr><td>Osprey 68</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>638 ft</td></tr>
      <tr><td>Pelican 68</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>675 ft</td></tr>
      <tr><td>Quarterdeck 68</td><td>Barge</td><td>Tampa</td><td>1964</td><td>712 ft</td></tr>
      <tr><td>Riptide 68</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>749 ft</td></tr>
      <tr><td>Sextant 68</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>786 ft</td></tr>
      <tr><td>Tern 68</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>823 ft</td></tr>
      <tr><td>Albatross 69</td><td>Tug</td><td>Galveston</td><td>2016</td><td>860 ft</td></tr>
      <tr><td>Bluefin 69</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>897 ft</td></tr>
      <tr><td>Cormorant 69</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>934 ft</td></tr>
      <tr><td>Dauntless 69</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>71 ft</td></tr>
      <tr><td>Ember 69</td><td>Barge</td><td>Tampa</td><td>2002</td><td>108 ft</td></tr>
      <tr><td>Fathom 69</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>145 ft</td></tr>
      <tr><td>Gale 69</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>182 ft</td></tr>
      <tr><td>Halyard 69</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>219 ft</td></tr>
      <tr><td>Ironside 69</td><td>Tug</td><td>Galveston</td><td>1988</td><td>256 ft</td></tr>
      <tr><td>Juniper 69</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>293 ft</td></tr>
      <tr><td>Kestrel 69</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>330 ft</td></tr>
      <tr><td>Lodestar 69</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>367 ft</td></tr>
      <tr><td>Mistral 69</td><td>Barge</td><td>Tampa</td><td>1974</td><td>404 ft</td></tr>
      <tr><td>Nautilus 69</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>441 ft</td></tr>
      <tr><td>Osprey 69</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>478 ft</td></tr>
      <tr><td>Pelican 69</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>515 ft</td></tr>
      <tr><td>Quarterdeck 69</td><td>Tug</td><td>Galveston</td><td>1960</td><td>552 ft</td></tr>
      <tr><td>Riptide 69</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>589 ft</td></tr>
      <tr><td>Sextant 69</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>626 ft</td></tr>
      <tr><td>Tern 69</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>663 ft</td></tr>
      <tr><td>Albatross 70</td><td>Barge</td><td>Tampa</td><td>2012</td><td>700 ft</td></tr>
      <tr><td>Bluefin 70</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>737 ft</td></tr>
      <tr><td>Cormorant 70</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>774 ft</td></tr>
      <tr><td>Dauntless 70</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>811 ft</td></tr>
      <tr><td>Ember 70</td><td>Tug</td><td>Galveston</td><td>1998</td><td>848 ft</td></tr>
      <tr><td>Fathom 70</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>885 ft</td></tr>
      <tr><td>Gale 70</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>922 ft</td></tr>
      <tr><td>Halyard 70</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>59 ft</td></tr>
      <tr><td>Ironside 70</td><td>Barge</td><td>Tampa</td><td>1984</td><td>96 ft</td></tr>
      <tr><td>Juniper 70</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>133 ft</td></tr>
      <tr><td>Kestrel 70</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>170 ft</td></tr>
      <tr><td>Lodestar 70</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>207 ft</td></tr>
      <tr><td>Mistral 70</td><td>Tug</td><td>Galveston</td><td>1970</td><td>244 ft</td></tr>
      <tr><td>Nautilus 70</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>281 ft</td></tr>
      <tr><td>Osprey 70</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>318 ft</td></tr>
      <tr><td>Pelican 70</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>355 ft</td></tr>
      <tr><td>Quarterdeck 70</td><td>Barge</td><td>Tampa</td><td>2022</td><td>392 ft</td></tr>
      <tr><td>Riptide 70</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>429 ft</td></tr>
      <tr><td>Sextant 70</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>466 ft</td></tr>
      <tr><td>Tern 70</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>503 ft</td></tr>
      <tr><td>Albatross 71</td><td>Tug</td><td>Galveston</td><td>2008</td><td>540 ft</td></tr>
      <tr><td>Bluefin 71</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>577 ft</td></tr>
      <tr><td>Cormorant 71</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>614 ft</td></tr>
      <tr><td>Dauntless 71</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>651 ft</td></tr>
      <tr><td>Ember 71</td><td>Barge</td><td>Tampa</td><td>1994</td><td>688 ft</td></tr>
      <tr><td>Fathom 71</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>725 ft</td></tr>
      <tr><td>Gale 71</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>762 ft</td></tr>
      <tr><td>Halyard 71</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>799 ft</td></tr>
      <tr><td>Ironside 71</td><td>Tug</td><td>Galveston</td><td>1980</td><td>836 ft</td></tr>
      <tr><td>Juniper 71</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>873 ft</td></tr>
      <tr><td>Kestrel 71</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>910 ft</td></tr>
      <tr><td>Lodestar 71</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>47 ft</td></tr>
      <tr><td>Mistral 71</td><td>Barge</td><td>Tampa</td><td>1966</td><td>84 ft</td></tr>
      <tr><td>Nautilus 71</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>121 ft</td></tr>
      <tr><td>Osprey 71</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>158 ft</td></tr>
      <tr><td>Pelican 71</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>195 ft</td></tr>
      <tr><td>Quarterdeck 71</td><td>Tug</td><td>Galveston</td><td>2018</td><td>232 ft</td></tr>
      <tr><td>Riptide 71</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>269 ft</td></tr>
      <tr><td>Sextant 71</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>306 ft</td></tr>
      <tr><td>Tern 71</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>343 ft</td></tr>
      <tr><td>Albatross 72</td><td>Barge</td><td>Tampa</td><td>2004</td><td>380 ft</td></tr>
      <tr><td>Bluefin 72</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>417 ft</td></tr>
      <tr><td>Cormorant 72</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>454 ft</td></tr>
      <tr><td>Dauntless 72</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>491 ft</td></tr>
      <tr><td>Ember 72</td><td>Tug</td><td>Galveston</td><td>1990</td><td>528 ft</td></tr>
      <tr><td>Fathom 72</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>565 ft</td></tr>
      <tr><td>Gale 72</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>602 ft</td></tr>
      <tr><td>Halyard 72</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>639 ft</td></tr>
      <tr><td>Ironside 72</td><td>Barge</td><td>Tampa</td><td>1976</td><td>676 ft</td></tr>
      <tr><td>Juniper 72</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>713 ft</td></tr>
      <tr><td>Kestrel 72</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>750 ft</td></tr>
      <tr><td>Lodestar 72</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>787 ft</td></tr>
      <tr><td>Mistral 72</td><td>Tug</td><td>Galveston</td><td>1962</td><td>824 ft</td></tr>
      <tr><td>Nautilus 72</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>861 ft</td></tr>
      <tr><td>Osprey 72</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>898 ft</td></tr>
      <tr><td>Pelican 72</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>935 ft</td></tr>
      <tr><td>Quarterdeck 72</td><td>Barge</td><td>Tampa</td><td>2014</td><td>72 ft</td></tr>
      <tr><td>Riptide 72</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>109 ft</td></tr>
      <tr><td>Sextant 72</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>146 ft</td></tr>
      <tr><td>Tern 72</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>183 ft</td></tr>
      <tr><td>Albatross 73</td><td>Tug</td><td>Galveston</td><td>2000</td><td>220 ft</td></tr>
      <tr><td>Bluefin 73</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>257 ft</td></tr>
      <tr><td>Cormorant 73</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>294 ft</td></tr>
      <tr><td>Dauntless 73</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>331 ft</td></tr>
      <tr><td>Ember 73</td><td>Barge</td><td>Tampa</td><td>1986</td><td>368 ft</td></tr>
      <tr><td>Fathom 73</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>405 ft</td></tr>
      <tr><td>Gale 73</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>442 ft</td></tr>
      <tr><td>Halyard 73</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>479 ft</td></tr>
      <tr><td>Ironside 73</td><td>Tug</td><td>Galveston</td><td>1972</td><td>516 ft</td></tr>
      <tr><td>Juniper 73</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>553 ft</td></tr>
      <tr><td>Kestrel 73</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>590 ft</td></tr>
      <tr><td>Lodestar 73</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>627 ft</td></tr>
      <tr><td>Mistral 73</td><td>Barge</td><td>Tampa</td><td>1958</td><td>664 ft</td></tr>
      <tr><td>Nautilus 73</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>701 ft</td></tr>
      <tr><td>Osprey 73</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>738 ft</td></tr>
      <tr><td>Pelican 73</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>775 ft</td></tr>
      <tr><td>Quarterdeck 73</td><td>Tug</td><td>Galveston</td><td>2010</td><td>812 ft</td></tr>
      <tr><td>Riptide 73</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>849 ft</td></tr>
      <tr><td>Sextant 73</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>886 ft</td></tr>
      <tr><td>Tern 73</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>923 ft</td></tr>
      <tr><td>Albatross 74</td><td>Barge</td><td>Tampa</td><td>1996</td><td>60 ft</td></tr>
      <tr><td>Bluefin 74</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>97 ft</td></tr>
      <tr><td>Cormorant 74</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>134 ft</td></tr>
      <tr><td>Dauntless 74</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>171 ft</td></tr>
      <tr><td>Ember 74</td><td>Tug</td><td>Galveston</td><td>1982</td><td>208 ft</td></tr>
      <tr><td>Fathom 74</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>245 ft</td></tr>
      <tr><td>Gale 74</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>282 ft</td></tr>
      <tr><td>Halyard 74</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>319 ft</td></tr>
      <tr><td>Ironside 74</td><td>Barge</td><td>Tampa</td><td>1968</td><td>356 ft</td></tr>
      <tr><td>Juniper 74</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>393 ft</td></tr>
      <tr><td>Kestrel 74</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>430 ft</td></tr>
      <tr><td>Lodestar 74</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>467 ft</td></tr>
      <tr><td>Mistral 74</td><td>Tug</td><td>Galveston</td><td>2020</td><td>504 ft</td></tr>
      <tr><td>Nautilus 74</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>541 ft</td></tr>
      <tr><td>Osprey 74</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>578 ft</td></tr>
      <tr><td>Pelican 74</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>615 ft</td></tr>
      <tr><td>Quarterdeck 74</td><td>Barge</td><td>Tampa</td><td>2006</td><td>652 ft</td></tr>
      <tr><td>Riptide 74</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>689 ft</td></tr>
      <tr><td>Sextant 74</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>726 ft</td></tr>
      <tr><td>Tern 74</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>763 ft</td></tr>
      <tr><td>Albatross 75</td><td>Tug</td><td>Galveston</td><td>1992</td><td>800 ft</td></tr>
      <tr><td>Bluefin 75</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>837 ft</td></tr>
      <tr><td>Cormorant 75</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>874 ft</td></tr>
      <tr><td>Dauntless 75</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>911 ft</td></tr>
      <tr><td>Ember 75</td><td>Barge</td><td>Tampa</td><td>1978</td><td>48 ft</td></tr>
      <tr><td>Fathom 75</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>85 ft</td></tr>
      <tr><td>Gale 75</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>122 ft</td></tr>
      <tr><td>Halyard 75</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>159 ft</td></tr>
      <tr><td>Ironside 75</td><td>Tug</td><td>Galveston</td><td>1964</td><td>196 ft</td></tr>
      <tr><td>Juniper 75</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>233 ft</td></tr>
      <tr><td>Kestrel 75</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>270 ft</td></tr>
      <tr><td>Lodestar 75</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>307 ft</td></tr>
      <tr><td>Mistral 75</td><td>Barge</td><td>Tampa</td><td>2016</td><td>344 ft</td></tr>
      <tr><td>Nautilus 75</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>381 ft</td></tr>
      <tr><td>Osprey 75</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>418 ft</td></tr>
      <tr><td>Pelican 75</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>455 ft</td></tr>
      <tr><td>Quarterdeck 75</td><td>Tug</td><td>Galveston</td><td>2002</td><td>492 ft</td></tr>
      <tr><td>Riptide 75</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>529 ft</td></tr>
      <tr><td>Sextant 75</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>566 ft</td></tr>
      <tr><td>Tern 75</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>603 ft</td></tr>
      <tr><td>Albatross 76</td><td>Barge</td><td>Tampa</td><td>1988</td><td>640 ft</td></tr>
      <tr><td>Bluefin 76</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>677 ft</td></tr>
      <tr><td>Cormorant 76</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>714 ft</td></tr>
      <tr><td>Dauntless 76</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>751 ft</td></tr>
      <tr><td>Ember 76</td><td>Tug</td><td>Galveston</td><td>1974</td><td>788 ft</td></tr>
      <tr><td>Fathom 76</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>825 ft</td></tr>
      <tr><td>Gale 76</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>862 ft</td></tr>
      <tr><td>Halyard 76</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>899 ft</td></tr>
      <tr><td>Ironside 76</td><td>Barge</td><td>Tampa</td><td>1960</td><td>936 ft</td></tr>
      <tr><td>Juniper 76</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>73 ft</td></tr>
      <tr><td>Kestrel 76</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>110 ft</td></tr>
      <tr><td>Lodestar 76</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>147 ft</td></tr>
      <tr><td>Mistral 76</td><td>Tug</td><td>Galveston</td><td>2012</td><td>184 ft</td></tr>
      <tr><td>Nautilus 76</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>221 ft</td></tr>
      <tr><td>Osprey 76</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>258 ft</td></tr>
      <tr><td>Pelican 76</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>295 ft</td></tr>
      <tr><td>Quarterdeck 76</td><td>Barge</td><td>Tampa</td><td>1998</td><td>332 ft</td></tr>
      <tr><td>Riptide 76</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>369 ft</td></tr>
      <tr><td>Sextant 76</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>406 ft</td></tr>
      <tr><td>Tern 76</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>443 ft</td></tr>
      <tr><td>Albatross 77</td><td>Tug</td><td>Galveston</td><td>1984</td><td>480 ft</td></tr>
      <tr><td>Bluefin 77</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>517 ft</td></tr>
      <tr><td>Cormorant 77</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>554 ft</td></tr>
      <tr><td>Dauntless 77</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>591 ft</td></tr>
      <tr><td>Ember 77</td><td>Barge</td><td>Tampa</td><td>1970</td><td>628 ft</td></tr>
      <tr><td>Fathom 77</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>665 ft</td></tr>
      <tr><td>Gale 77</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>702 ft</td></tr>
      <tr><td>Halyard 77</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>739 ft</td></tr>
      <tr><td>Ironside 77</td><td>Tug</td><td>Galveston</td><td>2022</td><td>776 ft</td></tr>
      <tr><td>Juniper 77</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>813 ft</td></tr>
      <tr><td>Kestrel 77</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>850 ft</td></tr>
      <tr><td>Lodestar 77</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>887 ft</td></tr>
      <tr><td>Mistral 77</td><td>Barge</td><td>Tampa</td><td>2008</td><td>924 ft</td></tr>
      <tr><td>Nautilus 77</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>61 ft</td></tr>
      <tr><td>Osprey 77</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>98 ft</td></tr>
      <tr><td>Pelican 77</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>135 ft</td></tr>
      <tr><td>Quarterdeck 77</td><td>Tug</td><td>Galveston</td><td>1994</td><td>172 ft</td></tr>
      <tr><td>Riptide 77</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>209 ft</td></tr>
      <tr><td>Sextant 77</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>246 ft</td></tr>
      <tr><td>Tern 77</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>283 ft</td></tr>
      <tr><td>Albatross 78</td><td>Barge</td><td>Tampa</td><td>1980</td><td>320 ft</td></tr>
      <tr><td>Bluefin 78</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>357 ft</td></tr>
      <tr><td>Cormorant 78</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>394 ft</td></tr>
      <tr><td>Dauntless 78</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>431 ft</td></tr>
      <tr><td>Ember 78</td><td>Tug</td><td>Galveston</td><td>1966</td><td>468 ft</td></tr>
      <tr><td>Fathom 78</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>505 ft</td></tr>
      <tr><td>Gale 78</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>542 ft</td></tr>
      <tr><td>Halyard 78</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>579 ft</td></tr>
      <tr><td>Ironside 78</td><td>Barge</td><td>Tampa</td><td>2018</td><td>616 ft</td></tr>
      <tr><td>Juniper 78</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>653 ft</td></tr>
      <tr><td>Kestrel 78</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>690 ft</td></tr>
      <tr><td>Lodestar 78</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>727 ft</td></tr>
      <tr><td>Mistral 78</td><td>Tug</td><td>Galveston</td><td>2004</td><td>764 ft</td></tr>
      <tr><td>Nautilus 78</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>801 ft</td></tr>
      <tr><td>Osprey 78</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>838 ft</td></tr>
      <tr><td>Pelican 78</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>875 ft</td></tr>
      <tr><td>Quarterdeck 78</td><td>Barge</td><td>Tampa</td><td>1990</td><td>912 ft</td></tr>
      <tr><td>Riptide 78</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>49 ft</td></tr>
      <tr><td>Sextant 78</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>86 ft</td></tr>
      <tr><td>Tern 78</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>123 ft</td></tr>
      <tr><td>Albatross 79</td><td>Tug</td><td>Galveston</td><td>1976</td><td>160 ft</td></tr>
      <tr><td>Bluefin 79</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>197 ft</td></tr>
      <tr><td>Cormorant 79</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>234 ft</td></tr>
      <tr><td>Dauntless 79</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>271 ft</td></tr>
      <tr><td>Ember 79</td><td>Barge</td><td>Tampa</td><td>1962</td><td>308 ft</td></tr>
      <tr><td>Fathom 79</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>345 ft</td></tr>
      <tr><td>Gale 79</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>382 ft</td></tr>
      <tr><td>Halyard 79</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>419 ft</td></tr>
      <tr><td>Ironside 79</td><td>Tug</td><td>Galveston</td><td>2014</td><td>456 ft</td></tr>
      <tr><td>Juniper 79</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>493 ft</td></tr>
      <tr><td>Kestrel 79</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>530 ft</td></tr>
      <tr><td>Lodestar 79</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>567 ft</td></tr>
      <tr><td>Mistral 79</td><td>Barge</td><td>Tampa</td><td>2000</td><td>604 ft</td></tr>
      <tr><td>Nautilus 79</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>641 ft</td></tr>
      <tr><td>Osprey 79</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>678 ft</td></tr>
      <tr><td>Pelican 79</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>715 ft</td></tr>
      <tr><td>Quarterdeck 79</td><td>Tug</td><td>Galveston</td><td>1986</td><td>752 ft</td></tr>
      <tr><td>Riptide 79</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>789 ft</td></tr>
      <tr><td>Sextant 79</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>826 ft</td></tr>
      <tr><td>Tern 79</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>863 ft</td></tr>
      <tr><td>Albatross 80</td><td>Barge</td><td>Tampa</td><td>1972</td><td>900 ft</td></tr>
      <tr><td>Bluefin 80</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>937 ft</td></tr>
      <tr><td>Cormorant 80</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>74 ft</td></tr>
      <tr><td>Dauntless 80</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>111 ft</td></tr>
      <tr><td>Ember 80</td><td>Tug</td><td>Galveston</td><td>1958</td><td>148 ft</td></tr>
      <tr><td>Fathom 80</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>185 ft</td></tr>
      <tr><td>Gale 80</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>222 ft</td></tr>
      <tr><td>Halyard 80</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>259 ft</td></tr>
      <tr><td>Ironside 80</td><td>Barge</td><td>Tampa</td><td>2010</td><td>296 ft</td></tr>
      <tr><td>Juniper 80</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>333 ft</td></tr>
      <tr><td>Kestrel 80</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>370 ft</td></tr>
      <tr><td>Lodestar 80</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>407 ft</td></tr>
      <tr><td>Mistral 80</td><td>Tug</td><td>Galveston</td><td>1996</td><td>444 ft</td></tr>
      <tr><td>Nautilus 80</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>481 ft</td></tr>
      <tr><td>Osprey 80</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>518 ft</td></tr>
      <tr><td>Pelican 80</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>555 ft</td></tr>
      <tr><td>Quarterdeck 80</td><td>Barge</td><td>Tampa</td><td>1982</td><td>592 ft</td></tr>
      <tr><td>Riptide 80</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>629 ft</td></tr>
      <tr><td>Sextant 80</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>666 ft</td></tr>
      <tr><td>Tern 80</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>703 ft</td></tr>
      <tr><td>Albatross 81</td><td>Tug</td><td>Galveston</td><td>1968</td><td>740 ft</td></tr>
      <tr><td>Bluefin 81</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>777 ft</td></tr>
      <tr><td>Cormorant 81</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>814 ft</td></tr>
      <tr><td>Dauntless 81</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>851 ft</td></tr>
      <tr><td>Ember 81</td><td>Barge</td><td>Tampa</td><td>2020</td><td>888 ft</td></tr>
      <tr><td>Fathom 81</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>925 ft</td></tr>
      <tr><td>Gale 81</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>62 ft</td></tr>
      <tr><td>Halyard 81</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>99 ft</td></tr>
      <tr><td>Ironside 81</td><td>Tug</td><td>Galveston</td><td>2006</td><td>136 ft</td></tr>
      <tr><td>Juniper 81</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>173 ft</td></tr>
      <tr><td>Kestrel 81</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>210 ft</td></tr>
      <tr><td>Lodestar 81</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>247 ft</td></tr>
      <tr><td>Mistral 81</td><td>Barge</td><td>Tampa</td><td>1992</td><td>284 ft</td></tr>
      <tr><td>Nautilus 81</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>321 ft</td></tr>
      <tr><td>Osprey 81</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>358 ft</td></tr>
      <tr><td>Pelican 81</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>395 ft</td></tr>
      <tr><td>Quarterdeck 81</td><td>Tug</td><td>Galveston</td><td>1978</td><td>432 ft</td></tr>
      <tr><td>Riptide 81</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>469 ft</td></tr>
      <tr><td>Sextant 81</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>506 ft</td></tr>
      <tr><td>Tern 81</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>543 ft</td></tr>
      <tr><td>Albatross 82</td><td>Barge</td><td>Tampa</td><td>1964</td><td>580 ft</td></tr>
      <tr><td>Bluefin 82</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>617 ft</td></tr>
      <tr><td>Cormorant 82</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>654 ft</td></tr>
      <tr><td>Dauntless 82</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>691 ft</td></tr>
      <tr><td>Ember 82</td><td>Tug</td><td>Galveston</td><td>2016</td><td>728 ft</td></tr>
      <tr><td>Fathom 82</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>765 ft</td></tr>
      <tr><td>Gale 82</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>802 ft</td></tr>
      <tr><td>Halyard 82</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>839 ft</td></tr>
      <tr><td>Ironside 82</td><td>Barge</td><td>Tampa</td><td>2002</td><td>876 ft</td></tr>
      <tr><td>Juniper 82</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>913 ft</td></tr>
      <tr><td>Kestrel 82</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>50 ft</td></tr>
      <tr><td>Lodestar 82</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>87 ft</td></tr>
      <tr><td>Mistral 82</td><td>Tug</td><td>Galveston</td><td>1988</td><td>124 ft</td></tr>
      <tr><td>Nautilus 82</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>161 ft</td></tr>
      <tr><td>Osprey 82</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>198 ft</td></tr>
      <tr><td>Pelican 82</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>235 ft</td></tr>
      <tr><td>Quarterdeck 82</td><td>Barge</td><td>Tampa</td><td>1974</td><td>272 ft</td></tr>
      <tr><td>Riptide 82</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>309 ft</td></tr>
      <tr><td>Sextant 82</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>346 ft</td></tr>
      <tr><td>Tern 82</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>383 ft</td></tr>
      <tr><td>Albatross 83</td><td>Tug</td><td>Galveston</td><td>1960</td><td>420 ft</td></tr>
      <tr><td>Bluefin 83</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>457 ft</td></tr>
      <tr><td>Cormorant 83</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>494 ft</td></tr>
      <tr><td>Dauntless 83</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>531 ft</td></tr>
      <tr><td>Ember 83</td><td>Barge</td><td>Tampa</td><td>2012</td><td>568 ft</td></tr>
      <tr><td>Fathom 83</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>605 ft</td></tr>
      <tr><td>Gale 83</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>642 ft</td></tr>
      <tr><td>Halyard 83</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>679 ft</td></tr>
      <tr><td>Ironside 83</td><td>Tug</td><td>Galveston</td><td>1998</td><td>716 ft</td></tr>
      <tr><td>Juniper 83</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>753 ft</td></tr>
      <tr><td>Kestrel 83</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>790 ft</td></tr>
      <tr><td>Lodestar 83</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>827 ft</td></tr>
      <tr><td>Mistral 83</td><td>Barge</td><td>Tampa</td><td>1984</td><td>864 ft</td></tr>
      <tr><td>Nautilus 83</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>901 ft</td></tr>
      <tr><td>Osprey 83</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>938 ft</td></tr>
      <tr><td>Pelican 83</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>75 ft</td></tr>
      <tr><td>Quarterdeck 83</td><td>Tug</td><td>Galveston</td><td>1970</td><td>112 ft</td></tr>
      <tr><td>Riptide 83</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>149 ft</td></tr>
      <tr><td>Sextant 83</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>186 ft</td></tr>
      <tr><td>Tern 83</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>223 ft</td></tr>
      <tr><td>Albatross 84</td><td>Barge</td><td>Tampa</td><td>2022</td><td>260 ft</td></tr>
      <tr><td>Bluefin 84</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>297 ft</td></tr>
      <tr><td>Cormorant 84</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>334 ft</td></tr>
      <tr><td>Dauntless 84</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>371 ft</td></tr>
      <tr><td>Ember 84</td><td>Tug</td><td>Galveston</td><td>2008</td><td>408 ft</td></tr>
      <tr><td>Fathom 84</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>445 ft</td></tr>
      <tr><td>Gale 84</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>482 ft</td></tr>
      <tr><td>Halyard 84</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>519 ft</td></tr>
      <tr><td>Ironside 84</td><td>Barge</td><td>Tampa</td><td>1994</td><td>556 ft</td></tr>
      <tr><td>Juniper 84</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>593 ft</td></tr>
      <tr><td>Kestrel 84</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>630 ft</td></tr>
      <tr><td>Lodestar 84</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>667 ft</td></tr>
      <tr><td>Mistral 84</td><td>Tug</td><td>Galveston</td><td>1980</td><td>704 ft</td></tr>
      <tr><td>Nautilus 84</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>741 ft</td></tr>
      <tr><td>Osprey 84</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>778 ft</td></tr>
      <tr><td>Pelican 84</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>815 ft</td></tr>
      <tr><td>Quarterdeck 84</td><td>Barge</td><td>Tampa</td><td>1966</td><td>852 ft</td></tr>
      <tr><td>Riptide 84</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>889 ft</td></tr>
      <tr><td>Sextant 84</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>926 ft</td></tr>
      <tr><td>Tern 84</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>63 ft</td></tr>
      <tr><td>Albatross 85</td><td>Tug</td><td>Galveston</td><td>2018</td><td>100 ft</td></tr>
      <tr><td>Bluefin 85</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>137 ft</td></tr>
      <tr><td>Cormorant 85</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>174 ft</td></tr>
      <tr><td>Dauntless 85</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>211 ft</td></tr>
      <tr><td>Ember 85</td><td>Barge</td><td>Tampa</td><td>2004</td><td>248 ft</td></tr>
      <tr><td>Fathom 85</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>285 ft</td></tr>
      <tr><td>Gale 85</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>322 ft</td></tr>
      <tr><td>Halyard 85</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>359 ft</td></tr>
      <tr><td>Ironside 85</td><td>Tug</td><td>Galveston</td><td>1990</td><td>396 ft</td></tr>
      <tr><td>Juniper 85</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>433 ft</td></tr>
      <tr><td>Kestrel 85</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>470 ft</td></tr>
      <tr><td>Lodestar 85</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>507 ft</td></tr>
      <tr><td>Mistral 85</td><td>Barge</td><td>Tampa</td><td>1976</td><td>544 ft</td></tr>
      <tr><td>Nautilus 85</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>581 ft</td></tr>
      <tr><td>Osprey 85</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>618 ft</td></tr>
      <tr><td>Pelican 85</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>655 ft</td></tr>
      <tr><td>Quarterdeck 85</td><td>Tug</td><td>Galveston</td><td>1962</td><td>692 ft</td></tr>
      <tr><td>Riptide 85</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>729 ft</td></tr>
      <tr><td>Sextant 85</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>766 ft</td></tr>
      <tr><td>Tern 85</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>803 ft</td></tr>
      <tr><td>Albatross 86</td><td>Barge</td><td>Tampa</td><td>2014</td><td>840 ft</td></tr>
      <tr><td>Bluefin 86</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>877 ft</td></tr>
      <tr><td>Cormorant 86</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>914 ft</td></tr>
      <tr><td>Dauntless 86</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>51 ft</td></tr>
      <tr><td>Ember 86</td><td>Tug</td><td>Galveston</td><td>2000</td><td>88 ft</td></tr>
      <tr><td>Fathom 86</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>125 ft</td></tr>
      <tr><td>Gale 86</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>162 ft</td></tr>
      <tr><td>Halyard 86</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>199 ft</td></tr>
      <tr><td>Ironside 86</td><td>Barge</td><td>Tampa</td><td>1986</td><td>236 ft</td></tr>
      <tr><td>Juniper 86</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>273 ft</td></tr>
      <tr><td>Kestrel 86</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>310 ft</td></tr>
      <tr><td>Lodestar 86</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>347 ft</td></tr>
      <tr><td>Mistral 86</td><td>Tug</td><td>Galveston</td><td>1972</td><td>384 ft</td></tr>
      <tr><td>Nautilus 86</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>421 ft</td></tr>
      <tr><td>Osprey 86</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>458 ft</td></tr>
      <tr><td>Pelican 86</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>495 ft</td></tr>
      <tr><td>Quarterdeck 86</td><td>Barge</td><td>Tampa</td><td>1958</td><td>532 ft</td></tr>
      <tr><td>Riptide 86</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>569 ft</td></tr>
      <tr><td>Sextant 86</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>606 ft</td></tr>
      <tr><td>Tern 86</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>643 ft</td></tr>
      <tr><td>Albatross 87</td><td>Tug</td><td>Galveston</td><td>2010</td><td>680 ft</td></tr>
      <tr><td>Bluefin 87</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>717 ft</td></tr>
      <tr><td>Cormorant 87</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>754 ft</td></tr>
      <tr><td>Dauntless 87</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>791 ft</td></tr>
      <tr><td>Ember 87</td><td>Barge</td><td>Tampa</td><td>1996</td><td>828 ft</td></tr>
      <tr><td>Fathom 87</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>865 ft</td></tr>
      <tr><td>Gale 87</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>902 ft</td></tr>
      <tr><td>Halyard 87</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>939 ft</td></tr>
      <tr><td>Ironside 87</td><td>Tug</td><td>Galveston</td><td>1982</td><td>76 ft</td></tr>
      <tr><td>Juniper 87</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>113 ft</td></tr>
      <tr><td>Kestrel 87</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>150 ft</td></tr>
      <tr><td>Lodestar 87</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>187 ft</td></tr>
      <tr><td>Mistral 87</td><td>Barge</td><td>Tampa</td><td>1968</td><td>224 ft</td></tr>
      <tr><td>Nautilus 87</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>261 ft</td></tr>
      <tr><td>Osprey 87</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>298 ft</td></tr>
      <tr><td>Pelican 87</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>335 ft</td></tr>
      <tr><td>Quarterdeck 87</td><td>Tug</td><td>Galveston</td><td>2020</td><td>372 ft</td></tr>
      <tr><td>Riptide 87</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>409 ft</td></tr>
      <tr><td>Sextant 87</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>446 ft</td></tr>
      <tr><td>Tern 87</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>483 ft</td></tr>
      <tr><td>Albatross 88</td><td>Barge</td><td>Tampa</td><td>2006</td><td>520 ft</td></tr>
      <tr><td>Bluefin 88</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>557 ft</td></tr>
      <tr><td>Cormorant 88</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>594 ft</td></tr>
      <tr><td>Dauntless 88</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>631 ft</td></tr>
      <tr><td>Ember 88</td><td>Tug</td><td>Galveston</td><td>1992</td><td>668 ft</td></tr>
      <tr><td>Fathom 88</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>705 ft</td></tr>
      <tr><td>Gale 88</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>742 ft</td></tr>
      <tr><td>Halyard 88</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>779 ft</td></tr>
      <tr><td>Ironside 88</td><td>Barge</td><td>Tampa</td><td>1978</td><td>816 ft</td></tr>
      <tr><td>Juniper 88</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>853 ft</td></tr>
      <tr><td>Kestrel 88</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>890 ft</td></tr>
      <tr><td>Lodestar 88</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>927 ft</td></tr>
      <tr><td>Mistral 88</td><td>Tug</td><td>Galveston</td><td>1964</td><td>64 ft</td></tr>
      <tr><td>Nautilus 88</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>101 ft</td></tr>
      <tr><td>Osprey 88</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>138 ft</td></tr>
      <tr><td>Pelican 88</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>175 ft</td></tr>
      <tr><td>Quarterdeck 88</td><td>Barge</td><td>Tampa</td><td>2016</td><td>212 ft</td></tr>
      <tr><td>Riptide 88</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>249 ft</td></tr>
      <tr><td>Sextant 88</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>286 ft</td></tr>
      <tr><td>Tern 88</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>323 ft</td></tr>
      <tr><td>Albatross 89</td><td>Tug</td><td>Galveston</td><td>2002</td><td>360 ft</td></tr>
      <tr><td>Bluefin 89</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>397 ft</td></tr>
      <tr><td>Cormorant 89</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>434 ft</td></tr>
      <tr><td>Dauntless 89</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>471 ft</td></tr>
      <tr><td>Ember 89</td><td>Barge</td><td>Tampa</td><td>1988</td><td>508 ft</td></tr>
      <tr><td>Fathom 89</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>545 ft</td></tr>
      <tr><td>Gale 89</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>582 ft</td></tr>
      <tr><td>Halyard 89</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>619 ft</td></tr>
      <tr><td>Ironside 89</td><td>Tug</td><td>Galveston</td><td>1974</td><td>656 ft</td></tr>
      <tr><td>Juniper 89</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>693 ft</td></tr>
      <tr><td>Kestrel 89</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>730 ft</td></tr>
      <tr><td>Lodestar 89</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>767 ft</td></tr>
      <tr><td>Mistral 89</td><td>Barge</td><td>Tampa</td><td>1960</td><td>804 ft</td></tr>
      <tr><td>Nautilus 89</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>841 ft</td></tr>
      <tr><td>Osprey 89</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>878 ft</td></tr>
      <tr><td>Pelican 89</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>915 ft</td></tr>
      <tr><td>Quarterdeck 89</td><td>Tug</td><td>Galveston</td><td>2012</td><td>52 ft</td></tr>
      <tr><td>Riptide 89</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>89 ft</td></tr>
      <tr><td>Sextant 89</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>126 ft</td></tr>
      <tr><td>Tern 89</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>163 ft</td></tr>
      <tr><td>Albatross 90</td><td>Barge</td><td>Tampa</td><td>1998</td><td>200 ft</td></tr>
      <tr><td>Bluefin 90</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>237 ft</td></tr>
      <tr><td>Cormorant 90</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>274 ft</td></tr>
      <tr><td>Dauntless 90</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>311 ft</td></tr>
      <tr><td>Ember 90</td><td>Tug</td><td>Galveston</td><td>1984</td><td>348 ft</td></tr>
      <tr><td>Fathom 90</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>385 ft</td></tr>
      <tr><td>Gale 90</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>422 ft</td></tr>
      <tr><td>Halyard 90</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>459 ft</td></tr>
      <tr><td>Ironside 90</td><td>Barge</td><td>Tampa</td><td>1970</td><td>496 ft</td></tr>
      <tr><td>Juniper 90</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>533 ft</td></tr>
      <tr><td>Kestrel 90</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>570 ft</td></tr>
      <tr><td>Lodestar 90</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>607 ft</td></tr>
      <tr><td>Mistral 90</td><td>Tug</td><td>Galveston</td><td>2022</td><td>644 ft</td></tr>
      <tr><td>Nautilus 90</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>681 ft</td></tr>
      <tr><td>Osprey 90</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>718 ft</td></tr>
      <tr><td>Pelican 90</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>755 ft</td></tr>
      <tr><td>Quarterdeck 90</td><td>Barge</td><td>Tampa</td><td>2008</td><td>792 ft</td></tr>
      <tr><td>Riptide 90</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>829 ft</td></tr>
      <tr><td>Sextant 90</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>866 ft</td></tr>
      <tr><td>Tern 90</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>903 ft</td></tr>
      <tr><td>Albatross 91</td><td>Tug</td><td>Galveston</td><td>1994</td><td>40 ft</td></tr>
      <tr><td>Bluefin 91</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>77 ft</td></tr>
      <tr><td>Cormorant 91</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>114 ft</td></tr>
      <tr><td>Dauntless 91</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>151 ft</td></tr>
      <tr><td>Ember 91</td><td>Barge</td><td>Tampa</td><td>1980</td><td>188 ft</td></tr>
      <tr><td>Fathom 91</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>225 ft</td></tr>
      <tr><td>Gale 91</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>262 ft</td></tr>
      <tr><td>Halyard 91</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>299 ft</td></tr>
      <tr><td>Ironside 91</td><td>Tug</td><td>Galveston</td><td>1966</td><td>336 ft</td></tr>
      <tr><td>Juniper 91</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>373 ft</td></tr>
      <tr><td>Kestrel 91</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>410 ft</td></tr>
      <tr><td>Lodestar 91</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>447 ft</td></tr>
      <tr><td>Mistral 91</td><td>Barge</td><td>Tampa</td><td>2018</td><td>484 ft</td></tr>
      <tr><td>Nautilus 91</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>521 ft</td></tr>
      <tr><td>Osprey 91</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>558 ft</td></tr>
      <tr><td>Pelican 91</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>595 ft</td></tr>
      <tr><td>Quarterdeck 91</td><td>Tug</td><td>Galveston</td><td>2004</td><td>632 ft</td></tr>
      <tr><td>Riptide 91</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>669 ft</td></tr>
      <tr><td>Sextant 91</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>706 ft</td></tr>
      <tr><td>Tern 91</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>743 ft</td></tr>
      <tr><td>Albatross 92</td><td>Barge</td><td>Tampa</td><td>1990</td><td>780 ft</td></tr>
      <tr><td>Bluefin 92</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>817 ft</td></tr>
      <tr><td>Cormorant 92</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>854 ft</td></tr>
      <tr><td>Dauntless 92</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>891 ft</td></tr>
      <tr><td>Ember 92</td><td>Tug</td><td>Galveston</td><td>1976</td><td>928 ft</td></tr>
      <tr><td>Fathom 92</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>65 ft</td></tr>
      <tr><td>Gale 92</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>102 ft</td></tr>
      <tr><td>Halyard 92</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>139 ft</td></tr>
      <tr><td>Ironside 92</td><td>Barge</td><td>Tampa</td><td>1962</td><td>176 ft</td></tr>
      <tr><td>Juniper 92</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>213 ft</td></tr>
      <tr><td>Kestrel 92</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>250 ft</td></tr>
      <tr><td>Lodestar 92</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>287 ft</td></tr>
      <tr><td>Mistral 92</td><td>Tug</td><td>Galveston</td><td>2014</td><td>324 ft</td></tr>
      <tr><td>Nautilus 92</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>361 ft</td></tr>
      <tr><td>Osprey 92</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>398 ft</td></tr>
      <tr><td>Pelican 92</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>435 ft</td></tr>
      <tr><td>Quarterdeck 92</td><td>Barge</td><td>Tampa</td><td>2000</td><td>472 ft</td></tr>
      <tr><td>Riptide 92</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>509 ft</td></tr>
      <tr><td>Sextant 92</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>546 ft</td></tr>
      <tr><td>Tern 92</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>583 ft</td></tr>
      <tr><td>Albatross 93</td><td>Tug</td><td>Galveston</td><td>1986</td><td>620 ft</td></tr>
      <tr><td>Bluefin 93</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>657 ft</td></tr>
      <tr><td>Cormorant 93</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>694 ft</td></tr>
      <tr><td>Dauntless 93</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>731 ft</td></tr>
      <tr><td>Ember 93</td><td>Barge</td><td>Tampa</td><td>1972</td><td>768 ft</td></tr>
      <tr><td>Fathom 93</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>805 ft</td></tr>
      <tr><td>Gale 93</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>842 ft</td></tr>
      <tr><td>Halyard 93</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>879 ft</td></tr>
      <tr><td>Ironside 93</td><td>Tug</td><td>Galveston</td><td>1958</td><td>916 ft</td></tr>
      <tr><td>Juniper 93</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>53 ft</td></tr>
      <tr><td>Kestrel 93</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>90 ft</td></tr>
      <tr><td>Lodestar 93</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>127 ft</td></tr>
      <tr><td>Mistral 93</td><td>Barge</td><td>Tampa</td><td>2010</td><td>164 ft</td></tr>
      <tr><td>Nautilus 93</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>201 ft</td></tr>
      <tr><td>Osprey 93</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>238 ft</td></tr>
      <tr><td>Pelican 93</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>275 ft</td></tr>
      <tr><td>Quarterdeck 93</td><td>Tug</td><td>Galveston</td><td>1996</td><td>312 ft</td></tr>
      <tr><td>Riptide 93</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>349 ft</td></tr>
      <tr><td>Sextant 93</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>386 ft</td></tr>
      <tr><td>Tern 93</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>423 ft</td></tr>
      <tr><td>Albatross 94</td><td>Barge</td><td>Tampa</td><td>1982</td><td>460 ft</td></tr>
      <tr><td>Bluefin 94</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>497 ft</td></tr>
      <tr><td>Cormorant 94</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>534 ft</td></tr>
      <tr><td>Dauntless 94</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>571 ft</td></tr>
      <tr><td>Ember 94</td><td>Tug</td><td>Galveston</td><td>1968</td><td>608 ft</td></tr>
      <tr><td>Fathom 94</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>645 ft</td></tr>
      <tr><td>Gale 94</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>682 ft</td></tr>
      <tr><td>Halyard 94</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>719 ft</td></tr>
      <tr><td>Ironside 94</td><td>Barge</td><td>Tampa</td><td>2020</td><td>756 ft</td></tr>
      <tr><td>Juniper 94</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>793 ft</td></tr>
      <tr><td>Kestrel 94</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>830 ft</td></tr>
      <tr><td>Lodestar 94</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>867 ft</td></tr>
      <tr><td>Mistral 94</td><td>Tug</td><td>Galveston</td><td>2006</td><td>904 ft</td></tr>
      <tr><td>Nautilus 94</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>41 ft</td></tr>
      <tr><td>Osprey 94</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>78 ft</td></tr>
      <tr><td>Pelican 94</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>115 ft</td></tr>
      <tr><td>Quarterdeck 94</td><td>Barge</td><td>Tampa</td><td>1992</td><td>152 ft</td></tr>
      <tr><td>Riptide 94</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>189 ft</td></tr>
      <tr><td>Sextant 94</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>226 ft</td></tr>
      <tr><td>Tern 94</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>263 ft</td></tr>
      <tr><td>Albatross 95</td><td>Tug</td><td>Galveston</td><td>1978</td><td>300 ft</td></tr>
      <tr><td>Bluefin 95</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>337 ft</td></tr>
      <tr><td>Cormorant 95</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>374 ft</td></tr>
      <tr><td>Dauntless 95</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>411 ft</td></tr>
      <tr><td>Ember 95</td><td>Barge</td><td>Tampa</td><td>1964</td><td>448 ft</td></tr>
      <tr><td>Fathom 95</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>485 ft</td></tr>
      <tr><td>Gale 95</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>522 ft</td></tr>
      <tr><td>Halyard 95</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>559 ft</td></tr>
      <tr><td>Ironside 95</td><td>Tug</td><td>Galveston</td><td>2016</td><td>596 ft</td></tr>
      <tr><td>Juniper 95</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>633 ft</td></tr>
      <tr><td>Kestrel 95</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>670 ft</td></tr>
      <tr><td>Lodestar 95</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>707 ft</td></tr>
      <tr><td>Mistral 95</td><td>Barge</td><td>Tampa</td><td>2002</td><td>744 ft</td></tr>
      <tr><td>Nautilus 95</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>781 ft</td></tr>
      <tr><td>Osprey 95</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>818 ft</td></tr>
      <tr><td>Pelican 95</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>855 ft</td></tr>
      <tr><td>Quarterdeck 95</td><td>Tug</td><td>Galveston</td><td>1988</td><td>892 ft</td></tr>
      <tr><td>Riptide 95</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>929 ft</td></tr>
      <tr><td>Sextant 95</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>66 ft</td></tr>
      <tr><td>Tern 95</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>103 ft</td></tr>
      <tr><td>Albatross 96</td><td>Barge</td><td>Tampa</td><td>1974</td><td>140 ft</td></tr>
      <tr><td>Bluefin 96</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>177 ft</td></tr>
      <tr><td>Cormorant 96</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>214 ft</td></tr>
      <tr><td>Dauntless 96</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>251 ft</td></tr>
      <tr><td>Ember 96</td><td>Tug</td><td>Galveston</td><td>1960</td><td>288 ft</td></tr>
      <tr><td>Fathom 96</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>325 ft</td></tr>
      <tr><td>Gale 96</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>362 ft</td></tr>
      <tr><td>Halyard 96</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>399 ft</td></tr>
      <tr><td>Ironside 96</td><td>Barge</td><td>Tampa</td><td>2012</td><td>436 ft</td></tr>
      <tr><td>Juniper 96</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>473 ft</td></tr>
      <tr><td>Kestrel 96</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>510 ft</td></tr>
      <tr><td>Lodestar 96</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>547 ft</td></tr>
      <tr><td>Mistral 96</td><td>Tug</td><td>Galveston</td><td>1998</td><td>584 ft</td></tr>
      <tr><td>Nautilus 96</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>621 ft</td></tr>
      <tr><td>Osprey 96</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>658 ft</td></tr>
      <tr><td>Pelican 96</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>695 ft</td></tr>
      <tr><td>Quarterdeck 96</td><td>Barge</td><td>Tampa</td><td>1984</td><td>732 ft</td></tr>
      <tr><td>Riptide 96</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>769 ft</td></tr>
      <tr><td>Sextant 96</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>806 ft</td></tr>
      <tr><td>Tern 96</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>843 ft</td></tr>
      <tr><td>Albatross 97</td><td>Tug</td><td>Galveston</td><td>1970</td><td>880 ft</td></tr>
      <tr><td>Bluefin 97</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>917 ft</td></tr>
      <tr><td>Cormorant 97</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>54 ft</td></tr>
      <tr><td>Dauntless 97</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>91 ft</td></tr>
      <tr><td>Ember 97</td><td>Barge</td><td>Tampa</td><td>2022</td><td>128 ft</td></tr>
      <tr><td>Fathom 97</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>165 ft</td></tr>
      <tr><td>Gale 97</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>202 ft</td></tr>
      <tr><td>Halyard 97</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>239 ft</td></tr>
      <tr><td>Ironside 97</td><td>Tug</td><td>Galveston</td><td>2008</td><td>276 ft</td></tr>
      <tr><td>Juniper 97</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>313 ft</td></tr>
      <tr><td>Kestrel 97</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>350 ft</td></tr>
      <tr><td>Lodestar 97</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>387 ft</td></tr>
      <tr><td>Mistral 97</td><td>Barge</td><td>Tampa</td><td>1994</td><td>424 ft</td></tr>
      <tr><td>Nautilus 97</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>461 ft</td></tr>
      <tr><td>Osprey 97</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>498 ft</td></tr>
      <tr><td>Pelican 97</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>535 ft</td></tr>
      <tr><td>Quarterdeck 97</td><td>Tug</td><td>Galveston</td><td>1980</td><td>572 ft</td></tr>
      <tr><td>Riptide 97</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>609 ft</td></tr>
      <tr><td>Sextant 97</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>646 ft</td></tr>
      <tr><td>Tern 97</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>683 ft</td></tr>
      <tr><td>Albatross 98</td><td>Barge</td><td>Tampa</td><td>1966</td><td>720 ft</td></tr>
      <tr><td>Bluefin 98</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>757 ft</td></tr>
      <tr><td>Cormorant 98</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>794 ft</td></tr>
      <tr><td>Dauntless 98</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>831 ft</td></tr>
      <tr><td>Ember 98</td><td>Tug</td><td>Galveston</td><td>2018</td><td>868 ft</td></tr>
      <tr><td>Fathom 98</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>905 ft</td></tr>
      <tr><td>Gale 98</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>42 ft</td></tr>
      <tr><td>Halyard 98</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>79 ft</td></tr>
      <tr><td>Ironside 98</td><td>Barge</td><td>Tampa</td><td>2004</td><td>116 ft</td></tr>
      <tr><td>Juniper 98</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>153 ft</td></tr>
      <tr><td>Kestrel 98</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>190 ft</td></tr>
      <tr><td>Lodestar 98</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>227 ft</td></tr>
      <tr><td>Mistral 98</td><td>Tug</td><td>Galveston</td><td>1990</td><td>264 ft</td></tr>
      <tr><td>Nautilus 98</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>301 ft</td></tr>
      <tr><td>Osprey 98</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>338 ft</td></tr>
      <tr><td>Pelican 98</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>375 ft</td></tr>
      <tr><td>Quarterdeck 98</td><td>Barge</td><td>Tampa</td><td>1976</td><td>412 ft</td></tr>
      <tr><td>Riptide 98</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>449 ft</td></tr>
      <tr><td>Sextant 98</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>486 ft</td></tr>
      <tr><td>Tern 98</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>523 ft</td></tr>
      <tr><td>Albatross 99</td><td>Tug</td><td>Galveston</td><td>1962</td><td>560 ft</td></tr>
      <tr><td>Bluefin 99</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>597 ft</td></tr>
      <tr><td>Cormorant 99</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>634 ft</td></tr>
      <tr><td>Dauntless 99</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>671 ft</td></tr>
      <tr><td>Ember 99</td><td>Barge</td><td>Tampa</td><td>2014</td><td>708 ft</td></tr>
      <tr><td>Fathom 99</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>745 ft</td></tr>
      <tr><td>Gale 99</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>782 ft</td></tr>
      <tr><td>Halyard 99</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>819 ft</td></tr>
      <tr><td>Ironside 99</td><td>Tug</td><td>Galveston</td><td>2000</td><td>856 ft</td></tr>
      <tr><td>Juniper 99</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>893 ft</td></tr>
      <tr><td>Kestrel 99</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>930 ft</td></tr>
      <tr><td>Lodestar 99</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>67 ft</td></tr>
      <tr><td>Mistral 99</td><td>Barge</td><td>Tampa</td><td>1986</td><td>104 ft</td></tr>
      <tr><td>Nautilus 99</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>141 ft</td></tr>
      <tr><td>Osprey 99</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>178 ft</td></tr>
      <tr><td>Pelican 99</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>215 ft</td></tr>
      <tr><td>Quarterdeck 99</td><td>Tug</td><td>Galveston</td><td>1972</td><td>252 ft</td></tr>
      <tr><td>Riptide 99</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>289 ft</td></tr>
      <tr><td>Sextant 99</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>326 ft</td></tr>
      <tr><td>Tern 99</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>363 ft</td></tr>
      <tr><td>Albatross 100</td><td>Barge</td><td>Tampa</td><td>1958</td><td>400 ft</td></tr>
      <tr><td>Bluefin 100</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>437 ft</td></tr>
      <tr><td>Cormorant 100</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>474 ft</td></tr>
      <tr><td>Dauntless 100</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>511 ft</td></tr>
      <tr><td>Ember 100</td><td>Tug</td><td>Galveston</td><td>2010</td><td>548 ft</td></tr>
      <tr><td>Fathom 100</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>585 ft</td></tr>
      <tr><td>Gale 100</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>622 ft</td></tr>
      <tr><td>Halyard 100</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>659 ft</td></tr>
      <tr><td>Ironside 100</td><td>Barge</td><td>Tampa</td><td>1996</td><td>696 ft</td></tr>
      <tr><td>Juniper 100</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>733 ft</td></tr>
      <tr><td>Kestrel 100</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>770 ft</td></tr>
      <tr><td>Lodestar 100</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>807 ft</td></tr>
      <tr><td>Mistral 100</td><td>Tug</td><td>Galveston</td><td>1982</td><td>844 ft</td></tr>
      <tr><td>Nautilus 100</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>881 ft</td></tr>
      <tr><td>Osprey 100</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>918 ft</td></tr>
      <tr><td>Pelican 100</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>55 ft</td></tr>
      <tr><td>Quarterdeck 100</td><td>Barge</td><td>Tampa</td><td>1968</td><td>92 ft</td></tr>
      <tr><td>Riptide 100</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>129 ft</td></tr>
      <tr><td>Sextant 100</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>166 ft</td></tr>
      <tr><td>Tern 100</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>203 ft</td></tr>
      <tr><td>Albatross 101</td><td>Tug</td><td>Galveston</td><td>2020</td><td>240 ft</td></tr>
      <tr><td>Bluefin 101</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>277 ft</td></tr>
      <tr><td>Cormorant 101</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>314 ft</td></tr>
      <tr><td>Dauntless 101</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>351 ft</td></tr>
      <tr><td>Ember 101</td><td>Barge</td><td>Tampa</td><td>2006</td><td>388 ft</td></tr>
      <tr><td>Fathom 101</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>425 ft</td></tr>
      <tr><td>Gale 101</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>462 ft</td></tr>
      <tr><td>Halyard 101</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>499 ft</td></tr>
      <tr><td>Ironside 101</td><td>Tug</td><td>Galveston</td><td>1992</td><td>536 ft</td></tr>
      <tr><td>Juniper 101</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>573 ft</td></tr>
      <tr><td>Kestrel 101</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>610 ft</td></tr>
      <tr><td>Lodestar 101</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>647 ft</td></tr>
      <tr><td>Mistral 101</td><td>Barge</td><td>Tampa</td><td>1978</td><td>684 ft</td></tr>
      <tr><td>Nautilus 101</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>721 ft</td></tr>
      <tr><td>Osprey 101</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>758 ft</td></tr>
      <tr><td>Pelican 101</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>795 ft</td></tr>
      <tr><td>Quarterdeck 101</td><td>Tug</td><td>Galveston</td><td>1964</td><td>832 ft</td></tr>
      <tr><td>Riptide 101</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>869 ft</td></tr>
      <tr><td>Sextant 101</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>906 ft</td></tr>
      <tr><td>Tern 101</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>43 ft</td></tr>
      <tr><td>Albatross 102</td><td>Barge</td><td>Tampa</td><td>2016</td><td>80 ft</td></tr>
      <tr><td>Bluefin 102</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>117 ft</td></tr>
      <tr><td>Cormorant 102</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>154 ft</td></tr>
      <tr><td>Dauntless 102</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>191 ft</td></tr>
      <tr><td>Ember 102</td><td>Tug</td><td>Galveston</td><td>2002</td><td>228 ft</td></tr>
      <tr><td>Fathom 102</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>265 ft</td></tr>
      <tr><td>Gale 102</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>302 ft</td></tr>
      <tr><td>Halyard 102</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>339 ft</td></tr>
      <tr><td>Ironside 102</td><td>Barge</td><td>Tampa</td><td>1988</td><td>376 ft</td></tr>
      <tr><td>Juniper 102</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>413 ft</td></tr>
      <tr><td>Kestrel 102</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>450 ft</td></tr>
      <tr><td>Lodestar 102</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>487 ft</td></tr>
      <tr><td>Mistral 102</td><td>Tug</td><td>Galveston</td><td>1974</td><td>524 ft</td></tr>
      <tr><td>Nautilus 102</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>561 ft</td></tr>
      <tr><td>Osprey 102</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>598 ft</td></tr>
      <tr><td>Pelican 102</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>635 ft</td></tr>
      <tr><td>Quarterdeck 102</td><td>Barge</td><td>Tampa</td><td>1960</td><td>672 ft</td></tr>
      <tr><td>Riptide 102</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>709 ft</td></tr>
      <tr><td>Sextant 102</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>746 ft</td></tr>
      <tr><td>Tern 102</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>783 ft</td></tr>
      <tr><td>Albatross 103</td><td>Tug</td><td>Galveston</td><td>2012</td><td>820 ft</td></tr>
      <tr><td>Bluefin 103</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>857 ft</td></tr>
      <tr><td>Cormorant 103</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>894 ft</td></tr>
      <tr><td>Dauntless 103</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>931 ft</td></tr>
      <tr><td>Ember 103</td><td>Barge</td><td>Tampa</td><td>1998</td><td>68 ft</td></tr>
      <tr><td>Fathom 103</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>105 ft</td></tr>
      <tr><td>Gale 103</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>142 ft</td></tr>
      <tr><td>Halyard 103</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>179 ft</td></tr>
      <tr><td>Ironside 103</td><td>Tug</td><td>Galveston</td><td>1984</td><td>216 ft</td></tr>
      <tr><td>Juniper 103</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>253 ft</td></tr>
      <tr><td>Kestrel 103</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>290 ft</td></tr>
      <tr><td>Lodestar 103</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>327 ft</td></tr>
      <tr><td>Mistral 103</td><td>Barge</td><td>Tampa</td><td>1970</td><td>364 ft</td></tr>
      <tr><td>Nautilus 103</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>401 ft</td></tr>
      <tr><td>Osprey 103</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>438 ft</td></tr>
      <tr><td>Pelican 103</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>475 ft</td></tr>
      <tr><td>Quarterdeck 103</td><td>Tug</td><td>Galveston</td><td>2022</td><td>512 ft</td></tr>
      <tr><td>Riptide 103</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>549 ft</td></tr>
      <tr><td>Sextant 103</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>586 ft</td></tr>
      <tr><td>Tern 103</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>623 ft</td></tr>
      <tr><td>Albatross 104</td><td>Barge</td><td>Tampa</td><td>2008</td><td>660 ft</td></tr>
      <tr><td>Bluefin 104</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>697 ft</td></tr>
      <tr><td>Cormorant 104</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>734 ft</td></tr>
      <tr><td>Dauntless 104</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>771 ft</td></tr>
      <tr><td>Ember 104</td><td>Tug</td><td>Galveston</td><td>1994</td><td>808 ft</td></tr>
      <tr><td>Fathom 104</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>845 ft</td></tr>
      <tr><td>Gale 104</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>882 ft</td></tr>
      <tr><td>Halyard 104</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>919 ft</td></tr>
      <tr><td>Ironside 104</td><td>Barge</td><td>Tampa</td><td>1980</td><td>56 ft</td></tr>
      <tr><td>Juniper 104</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>93 ft</td></tr>
      <tr><td>Kestrel 104</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>130 ft</td></tr>
      <tr><td>Lodestar 104</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>167 ft</td></tr>
      <tr><td>Mistral 104</td><td>Tug</td><td>Galveston</td><td>1966</td><td>204 ft</td></tr>
      <tr><td>Nautilus 104</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>241 ft</td></tr>
      <tr><td>Osprey 104</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>278 ft</td></tr>
      <tr><td>Pelican 104</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>315 ft</td></tr>
      <tr><td>Quarterdeck 104</td><td>Barge</td><td>Tampa</td><td>2018</td><td>352 ft</td></tr>
      <tr><td>Riptide 104</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>389 ft</td></tr>
      <tr><td>Sextant 104</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>426 ft</td></tr>
      <tr><td>Tern 104</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>463 ft</td></tr>
      <tr><td>Albatross 105</td><td>Tug</td><td>Galveston</td><td>2004</td><td>500 ft</td></tr>
      <tr><td>Bluefin 105</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>537 ft</td></tr>
      <tr><td>Cormorant 105</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>574 ft</td></tr>
      <tr><td>Dauntless 105</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>611 ft</td></tr>
      <tr><td>Ember 105</td><td>Barge</td><td>Tampa</td><td>1990</td><td>648 ft</td></tr>
      <tr><td>Fathom 105</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>685 ft</td></tr>
      <tr><td>Gale 105</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>722 ft</td></tr>
      <tr><td>Halyard 105</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>759 ft</td></tr>
      <tr><td>Ironside 105</td><td>Tug</td><td>Galveston</td><td>1976</td><td>796 ft</td></tr>
      <tr><td>Juniper 105</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>833 ft</td></tr>
      <tr><td>Kestrel 105</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>870 ft</td></tr>
      <tr><td>Lodestar 105</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>907 ft</td></tr>
      <tr><td>Mistral 105</td><td>Barge</td><td>Tampa</td><td>1962</td><td>44 ft</td></tr>
      <tr><td>Nautilus 105</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>81 ft</td></tr>
      <tr><td>Osprey 105</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>118 ft</td></tr>
      <tr><td>Pelican 105</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>155 ft</td></tr>
      <tr><td>Quarterdeck 105</td><td>Tug</td><td>Galveston</td><td>2014</td><td>192 ft</td></tr>
      <tr><td>Riptide 105</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>229 ft</td></tr>
      <tr><td>Sextant 105</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>266 ft</td></tr>
      <tr><td>Tern 105</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>303 ft</td></tr>
      <tr><td>Albatross 106</td><td>Barge</td><td>Tampa</td><td>2000</td><td>340 ft</td></tr>
      <tr><td>Bluefin 106</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>377 ft</td></tr>
      <tr><td>Cormorant 106</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>414 ft</td></tr>
      <tr><td>Dauntless 106</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>451 ft</td></tr>
      <tr><td>Ember 106</td><td>Tug</td><td>Galveston</td><td>1986</td><td>488 ft</td></tr>
      <tr><td>Fathom 106</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>525 ft</td></tr>
      <tr><td>Gale 106</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>562 ft</td></tr>
      <tr><td>Halyard 106</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>599 ft</td></tr>
      <tr><td>Ironside 106</td><td>Barge</td><td>Tampa</td><td>1972</td><td>636 ft</td></tr>
      <tr><td>Juniper 106</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>673 ft</td></tr>
      <tr><td>Kestrel 106</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>710 ft</td></tr>
      <tr><td>Lodestar 106</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>747 ft</td></tr>
      <tr><td>Mistral 106</td><td>Tug</td><td>Galveston</td><td>1958</td><td>784 ft</td></tr>
      <tr><td>Nautilus 106</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>821 ft</td></tr>
      <tr><td>Osprey 106</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>858 ft</td></tr>
      <tr><td>Pelican 106</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>895 ft</td></tr>
      <tr><td>Quarterdeck 106</td><td>Barge</td><td>Tampa</td><td>2010</td><td>932 ft</td></tr>
      <tr><td>Riptide 106</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>69 ft</td></tr>
      <tr><td>Sextant 106</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>106 ft</td></tr>
      <tr><td>Tern 106</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>143 ft</td></tr>
      <tr><td>Albatross 107</td><td>Tug</td><td>Galveston</td><td>1996</td><td>180 ft</td></tr>
      <tr><td>Bluefin 107</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>217 ft</td></tr>
      <tr><td>Cormorant 107</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>254 ft</td></tr>
      <tr><td>Dauntless 107</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>291 ft</td></tr>
      <tr><td>Ember 107</td><td>Barge</td><td>Tampa</td><td>1982</td><td>328 ft</td></tr>
      <tr><td>Fathom 107</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>365 ft</td></tr>
      <tr><td>Gale 107</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>402 ft</td></tr>
      <tr><td>Halyard 107</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>439 ft</td></tr>
      <tr><td>Ironside 107</td><td>Tug</td><td>Galveston</td><td>1968</td><td>476 ft</td></tr>
      <tr><td>Juniper 107</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>513 ft</td></tr>
      <tr><td>Kestrel 107</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>550 ft</td></tr>
      <tr><td>Lodestar 107</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>587 ft</td></tr>
      <tr><td>Mistral 107</td><td>Barge</td><td>Tampa</td><td>2020</td><td>624 ft</td></tr>
      <tr><td>Nautilus 107</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>661 ft</td></tr>
      <tr><td>Osprey 107</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>698 ft</td></tr>
      <tr><td>Pelican 107</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>735 ft</td></tr>
      <tr><td>Quarterdeck 107</td><td>Tug</td><td>Galveston</td><td>2006</td><td>772 ft</td></tr>
      <tr><td>Riptide 107</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>809 ft</td></tr>
      <tr><td>Sextant 107</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>846 ft</td></tr>
      <tr><td>Tern 107</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>883 ft</td></tr>
      <tr><td>Albatross 108</td><td>Barge</td><td>Tampa</td><td>1992</td><td>920 ft</td></tr>
      <tr><td>Bluefin 108</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>57 ft</td></tr>
      <tr><td>Cormorant 108</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>94 ft</td></tr>
      <tr><td>Dauntless 108</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>131 ft</td></tr>
      <tr><td>Ember 108</td><td>Tug</td><td>Galveston</td><td>1978</td><td>168 ft</td></tr>
      <tr><td>Fathom 108</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>205 ft</td></tr>
      <tr><td>Gale 108</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>242 ft</td></tr>
      <tr><td>Halyard 108</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>279 ft</td></tr>
      <tr><td>Ironside 108</td><td>Barge</td><td>Tampa</td><td>1964</td><td>316 ft</td></tr>
      <tr><td>Juniper 108</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>353 ft</td></tr>
    </tbody>
  </table>
</div>
</main>
<script>
const tb = document.querySelector(''#t tbody'');
document.getElementById(''f'').oninput = (e) => { const v = e.target.value.toLowerCase(); [...tb.rows].forEach((r) => r.style.display = r.textContent.toLowerCase().includes(v) ? '''' : ''none''); };
let dir = 1;
document.querySelectorAll(''th'').forEach((th) => th.onclick = () => {
  const k = +th.dataset.k; dir = -dir;
  [...tb.rows].sort((a, b) => a.cells[k].textContent.localeCompare(b.cells[k].textContent, undefined, { numeric: true }) * dir).forEach((r) => tb.append(r));
});
</script>
</body>
</html>
', 211165, 4, 2, '2026-11-28T12:49:00+00:00', '2026-11-28T12:49:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('3338dd4e-6736-553a-97b5-8ffe19765e13', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', 'f81a137d-73a9-52e9-9432-9a4c42184016', 'Gulf Fleet Registry', 'file', 'registry.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Gulf Fleet Registry</title>
<style>
  :root { --accent: #1e3a8a; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  table { width: 100%; border-collapse: collapse; }
  th, td { padding: 8px 14px; text-align: left; border-bottom: 1px solid #edf1f4; }
  thead th { position: sticky; top: 0; background: var(--accent); color: #fff; cursor: pointer; }
</style>
</head>
<body>
<main>
<h1>Gulf Fleet Registry</h1>
<p class="sub">Every vessel homeported on the Gulf, searchable. Click a header to sort.</p>
<input id="f" placeholder="Search by name, type or port" style="margin-bottom:16px">
<div class="card" style="padding:0;overflow:hidden">
  <table id="t">
    <thead><tr><th data-k="0">Name</th><th data-k="1">Type</th><th data-k="2">Home port</th><th data-k="3">Built</th><th data-k="4">Length</th></tr></thead>
    <tbody>
      <tr><td>Albatross 1</td><td>Tug</td><td>Galveston</td><td>1958</td><td>40 ft</td></tr>
      <tr><td>Bluefin 1</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>77 ft</td></tr>
      <tr><td>Cormorant 1</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>114 ft</td></tr>
      <tr><td>Dauntless 1</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>151 ft</td></tr>
      <tr><td>Ember 1</td><td>Barge</td><td>Tampa</td><td>2010</td><td>188 ft</td></tr>
      <tr><td>Fathom 1</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>225 ft</td></tr>
      <tr><td>Gale 1</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>262 ft</td></tr>
      <tr><td>Halyard 1</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>299 ft</td></tr>
      <tr><td>Ironside 1</td><td>Tug</td><td>Galveston</td><td>1996</td><td>336 ft</td></tr>
      <tr><td>Juniper 1</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>373 ft</td></tr>
      <tr><td>Kestrel 1</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>410 ft</td></tr>
      <tr><td>Lodestar 1</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>447 ft</td></tr>
      <tr><td>Mistral 1</td><td>Barge</td><td>Tampa</td><td>1982</td><td>484 ft</td></tr>
      <tr><td>Nautilus 1</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>521 ft</td></tr>
      <tr><td>Osprey 1</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>558 ft</td></tr>
      <tr><td>Pelican 1</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>595 ft</td></tr>
      <tr><td>Quarterdeck 1</td><td>Tug</td><td>Galveston</td><td>1968</td><td>632 ft</td></tr>
      <tr><td>Riptide 1</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>669 ft</td></tr>
      <tr><td>Sextant 1</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>706 ft</td></tr>
      <tr><td>Tern 1</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>743 ft</td></tr>
      <tr><td>Albatross 2</td><td>Barge</td><td>Tampa</td><td>2020</td><td>780 ft</td></tr>
      <tr><td>Bluefin 2</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>817 ft</td></tr>
      <tr><td>Cormorant 2</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>854 ft</td></tr>
      <tr><td>Dauntless 2</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>891 ft</td></tr>
      <tr><td>Ember 2</td><td>Tug</td><td>Galveston</td><td>2006</td><td>928 ft</td></tr>
      <tr><td>Fathom 2</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>65 ft</td></tr>
      <tr><td>Gale 2</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>102 ft</td></tr>
      <tr><td>Halyard 2</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>139 ft</td></tr>
      <tr><td>Ironside 2</td><td>Barge</td><td>Tampa</td><td>1992</td><td>176 ft</td></tr>
      <tr><td>Juniper 2</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>213 ft</td></tr>
      <tr><td>Kestrel 2</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>250 ft</td></tr>
      <tr><td>Lodestar 2</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>287 ft</td></tr>
      <tr><td>Mistral 2</td><td>Tug</td><td>Galveston</td><td>1978</td><td>324 ft</td></tr>
      <tr><td>Nautilus 2</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>361 ft</td></tr>
      <tr><td>Osprey 2</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>398 ft</td></tr>
      <tr><td>Pelican 2</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>435 ft</td></tr>
      <tr><td>Quarterdeck 2</td><td>Barge</td><td>Tampa</td><td>1964</td><td>472 ft</td></tr>
      <tr><td>Riptide 2</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>509 ft</td></tr>
      <tr><td>Sextant 2</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>546 ft</td></tr>
      <tr><td>Tern 2</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>583 ft</td></tr>
      <tr><td>Albatross 3</td><td>Tug</td><td>Galveston</td><td>2016</td><td>620 ft</td></tr>
      <tr><td>Bluefin 3</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>657 ft</td></tr>
      <tr><td>Cormorant 3</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>694 ft</td></tr>
      <tr><td>Dauntless 3</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>731 ft</td></tr>
      <tr><td>Ember 3</td><td>Barge</td><td>Tampa</td><td>2002</td><td>768 ft</td></tr>
      <tr><td>Fathom 3</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>805 ft</td></tr>
      <tr><td>Gale 3</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>842 ft</td></tr>
      <tr><td>Halyard 3</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>879 ft</td></tr>
      <tr><td>Ironside 3</td><td>Tug</td><td>Galveston</td><td>1988</td><td>916 ft</td></tr>
      <tr><td>Juniper 3</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>53 ft</td></tr>
      <tr><td>Kestrel 3</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>90 ft</td></tr>
      <tr><td>Lodestar 3</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>127 ft</td></tr>
      <tr><td>Mistral 3</td><td>Barge</td><td>Tampa</td><td>1974</td><td>164 ft</td></tr>
      <tr><td>Nautilus 3</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>201 ft</td></tr>
      <tr><td>Osprey 3</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>238 ft</td></tr>
      <tr><td>Pelican 3</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>275 ft</td></tr>
      <tr><td>Quarterdeck 3</td><td>Tug</td><td>Galveston</td><td>1960</td><td>312 ft</td></tr>
      <tr><td>Riptide 3</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>349 ft</td></tr>
      <tr><td>Sextant 3</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>386 ft</td></tr>
      <tr><td>Tern 3</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>423 ft</td></tr>
      <tr><td>Albatross 4</td><td>Barge</td><td>Tampa</td><td>2012</td><td>460 ft</td></tr>
      <tr><td>Bluefin 4</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>497 ft</td></tr>
      <tr><td>Cormorant 4</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>534 ft</td></tr>
      <tr><td>Dauntless 4</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>571 ft</td></tr>
      <tr><td>Ember 4</td><td>Tug</td><td>Galveston</td><td>1998</td><td>608 ft</td></tr>
      <tr><td>Fathom 4</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>645 ft</td></tr>
      <tr><td>Gale 4</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>682 ft</td></tr>
      <tr><td>Halyard 4</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>719 ft</td></tr>
      <tr><td>Ironside 4</td><td>Barge</td><td>Tampa</td><td>1984</td><td>756 ft</td></tr>
      <tr><td>Juniper 4</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>793 ft</td></tr>
      <tr><td>Kestrel 4</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>830 ft</td></tr>
      <tr><td>Lodestar 4</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>867 ft</td></tr>
      <tr><td>Mistral 4</td><td>Tug</td><td>Galveston</td><td>1970</td><td>904 ft</td></tr>
      <tr><td>Nautilus 4</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>41 ft</td></tr>
      <tr><td>Osprey 4</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>78 ft</td></tr>
      <tr><td>Pelican 4</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>115 ft</td></tr>
      <tr><td>Quarterdeck 4</td><td>Barge</td><td>Tampa</td><td>2022</td><td>152 ft</td></tr>
      <tr><td>Riptide 4</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>189 ft</td></tr>
      <tr><td>Sextant 4</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>226 ft</td></tr>
      <tr><td>Tern 4</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>263 ft</td></tr>
      <tr><td>Albatross 5</td><td>Tug</td><td>Galveston</td><td>2008</td><td>300 ft</td></tr>
      <tr><td>Bluefin 5</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>337 ft</td></tr>
      <tr><td>Cormorant 5</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>374 ft</td></tr>
      <tr><td>Dauntless 5</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>411 ft</td></tr>
      <tr><td>Ember 5</td><td>Barge</td><td>Tampa</td><td>1994</td><td>448 ft</td></tr>
      <tr><td>Fathom 5</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>485 ft</td></tr>
      <tr><td>Gale 5</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>522 ft</td></tr>
      <tr><td>Halyard 5</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>559 ft</td></tr>
      <tr><td>Ironside 5</td><td>Tug</td><td>Galveston</td><td>1980</td><td>596 ft</td></tr>
      <tr><td>Juniper 5</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>633 ft</td></tr>
      <tr><td>Kestrel 5</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>670 ft</td></tr>
      <tr><td>Lodestar 5</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>707 ft</td></tr>
      <tr><td>Mistral 5</td><td>Barge</td><td>Tampa</td><td>1966</td><td>744 ft</td></tr>
      <tr><td>Nautilus 5</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>781 ft</td></tr>
      <tr><td>Osprey 5</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>818 ft</td></tr>
      <tr><td>Pelican 5</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>855 ft</td></tr>
      <tr><td>Quarterdeck 5</td><td>Tug</td><td>Galveston</td><td>2018</td><td>892 ft</td></tr>
      <tr><td>Riptide 5</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>929 ft</td></tr>
      <tr><td>Sextant 5</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>66 ft</td></tr>
      <tr><td>Tern 5</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>103 ft</td></tr>
      <tr><td>Albatross 6</td><td>Barge</td><td>Tampa</td><td>2004</td><td>140 ft</td></tr>
      <tr><td>Bluefin 6</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>177 ft</td></tr>
      <tr><td>Cormorant 6</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>214 ft</td></tr>
      <tr><td>Dauntless 6</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>251 ft</td></tr>
      <tr><td>Ember 6</td><td>Tug</td><td>Galveston</td><td>1990</td><td>288 ft</td></tr>
      <tr><td>Fathom 6</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>325 ft</td></tr>
      <tr><td>Gale 6</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>362 ft</td></tr>
      <tr><td>Halyard 6</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>399 ft</td></tr>
      <tr><td>Ironside 6</td><td>Barge</td><td>Tampa</td><td>1976</td><td>436 ft</td></tr>
      <tr><td>Juniper 6</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>473 ft</td></tr>
      <tr><td>Kestrel 6</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>510 ft</td></tr>
      <tr><td>Lodestar 6</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>547 ft</td></tr>
      <tr><td>Mistral 6</td><td>Tug</td><td>Galveston</td><td>1962</td><td>584 ft</td></tr>
      <tr><td>Nautilus 6</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>621 ft</td></tr>
      <tr><td>Osprey 6</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>658 ft</td></tr>
      <tr><td>Pelican 6</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>695 ft</td></tr>
      <tr><td>Quarterdeck 6</td><td>Barge</td><td>Tampa</td><td>2014</td><td>732 ft</td></tr>
      <tr><td>Riptide 6</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>769 ft</td></tr>
      <tr><td>Sextant 6</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>806 ft</td></tr>
      <tr><td>Tern 6</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>843 ft</td></tr>
      <tr><td>Albatross 7</td><td>Tug</td><td>Galveston</td><td>2000</td><td>880 ft</td></tr>
      <tr><td>Bluefin 7</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>917 ft</td></tr>
      <tr><td>Cormorant 7</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>54 ft</td></tr>
      <tr><td>Dauntless 7</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>91 ft</td></tr>
      <tr><td>Ember 7</td><td>Barge</td><td>Tampa</td><td>1986</td><td>128 ft</td></tr>
      <tr><td>Fathom 7</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>165 ft</td></tr>
      <tr><td>Gale 7</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>202 ft</td></tr>
      <tr><td>Halyard 7</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>239 ft</td></tr>
      <tr><td>Ironside 7</td><td>Tug</td><td>Galveston</td><td>1972</td><td>276 ft</td></tr>
      <tr><td>Juniper 7</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>313 ft</td></tr>
      <tr><td>Kestrel 7</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>350 ft</td></tr>
      <tr><td>Lodestar 7</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>387 ft</td></tr>
      <tr><td>Mistral 7</td><td>Barge</td><td>Tampa</td><td>1958</td><td>424 ft</td></tr>
      <tr><td>Nautilus 7</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>461 ft</td></tr>
      <tr><td>Osprey 7</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>498 ft</td></tr>
      <tr><td>Pelican 7</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>535 ft</td></tr>
      <tr><td>Quarterdeck 7</td><td>Tug</td><td>Galveston</td><td>2010</td><td>572 ft</td></tr>
      <tr><td>Riptide 7</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>609 ft</td></tr>
      <tr><td>Sextant 7</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>646 ft</td></tr>
      <tr><td>Tern 7</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>683 ft</td></tr>
      <tr><td>Albatross 8</td><td>Barge</td><td>Tampa</td><td>1996</td><td>720 ft</td></tr>
      <tr><td>Bluefin 8</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>757 ft</td></tr>
      <tr><td>Cormorant 8</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>794 ft</td></tr>
      <tr><td>Dauntless 8</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>831 ft</td></tr>
      <tr><td>Ember 8</td><td>Tug</td><td>Galveston</td><td>1982</td><td>868 ft</td></tr>
      <tr><td>Fathom 8</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>905 ft</td></tr>
      <tr><td>Gale 8</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>42 ft</td></tr>
      <tr><td>Halyard 8</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>79 ft</td></tr>
      <tr><td>Ironside 8</td><td>Barge</td><td>Tampa</td><td>1968</td><td>116 ft</td></tr>
      <tr><td>Juniper 8</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>153 ft</td></tr>
      <tr><td>Kestrel 8</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>190 ft</td></tr>
      <tr><td>Lodestar 8</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>227 ft</td></tr>
      <tr><td>Mistral 8</td><td>Tug</td><td>Galveston</td><td>2020</td><td>264 ft</td></tr>
      <tr><td>Nautilus 8</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>301 ft</td></tr>
      <tr><td>Osprey 8</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>338 ft</td></tr>
      <tr><td>Pelican 8</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>375 ft</td></tr>
      <tr><td>Quarterdeck 8</td><td>Barge</td><td>Tampa</td><td>2006</td><td>412 ft</td></tr>
      <tr><td>Riptide 8</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>449 ft</td></tr>
      <tr><td>Sextant 8</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>486 ft</td></tr>
      <tr><td>Tern 8</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>523 ft</td></tr>
      <tr><td>Albatross 9</td><td>Tug</td><td>Galveston</td><td>1992</td><td>560 ft</td></tr>
      <tr><td>Bluefin 9</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>597 ft</td></tr>
      <tr><td>Cormorant 9</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>634 ft</td></tr>
      <tr><td>Dauntless 9</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>671 ft</td></tr>
      <tr><td>Ember 9</td><td>Barge</td><td>Tampa</td><td>1978</td><td>708 ft</td></tr>
      <tr><td>Fathom 9</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>745 ft</td></tr>
      <tr><td>Gale 9</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>782 ft</td></tr>
      <tr><td>Halyard 9</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>819 ft</td></tr>
      <tr><td>Ironside 9</td><td>Tug</td><td>Galveston</td><td>1964</td><td>856 ft</td></tr>
      <tr><td>Juniper 9</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>893 ft</td></tr>
      <tr><td>Kestrel 9</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>930 ft</td></tr>
      <tr><td>Lodestar 9</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>67 ft</td></tr>
      <tr><td>Mistral 9</td><td>Barge</td><td>Tampa</td><td>2016</td><td>104 ft</td></tr>
      <tr><td>Nautilus 9</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>141 ft</td></tr>
      <tr><td>Osprey 9</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>178 ft</td></tr>
      <tr><td>Pelican 9</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>215 ft</td></tr>
      <tr><td>Quarterdeck 9</td><td>Tug</td><td>Galveston</td><td>2002</td><td>252 ft</td></tr>
      <tr><td>Riptide 9</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>289 ft</td></tr>
      <tr><td>Sextant 9</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>326 ft</td></tr>
      <tr><td>Tern 9</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>363 ft</td></tr>
      <tr><td>Albatross 10</td><td>Barge</td><td>Tampa</td><td>1988</td><td>400 ft</td></tr>
      <tr><td>Bluefin 10</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>437 ft</td></tr>
      <tr><td>Cormorant 10</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>474 ft</td></tr>
      <tr><td>Dauntless 10</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>511 ft</td></tr>
      <tr><td>Ember 10</td><td>Tug</td><td>Galveston</td><td>1974</td><td>548 ft</td></tr>
      <tr><td>Fathom 10</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>585 ft</td></tr>
      <tr><td>Gale 10</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>622 ft</td></tr>
      <tr><td>Halyard 10</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>659 ft</td></tr>
      <tr><td>Ironside 10</td><td>Barge</td><td>Tampa</td><td>1960</td><td>696 ft</td></tr>
      <tr><td>Juniper 10</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>733 ft</td></tr>
      <tr><td>Kestrel 10</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>770 ft</td></tr>
      <tr><td>Lodestar 10</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>807 ft</td></tr>
      <tr><td>Mistral 10</td><td>Tug</td><td>Galveston</td><td>2012</td><td>844 ft</td></tr>
      <tr><td>Nautilus 10</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>881 ft</td></tr>
      <tr><td>Osprey 10</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>918 ft</td></tr>
      <tr><td>Pelican 10</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>55 ft</td></tr>
      <tr><td>Quarterdeck 10</td><td>Barge</td><td>Tampa</td><td>1998</td><td>92 ft</td></tr>
      <tr><td>Riptide 10</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>129 ft</td></tr>
      <tr><td>Sextant 10</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>166 ft</td></tr>
      <tr><td>Tern 10</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>203 ft</td></tr>
      <tr><td>Albatross 11</td><td>Tug</td><td>Galveston</td><td>1984</td><td>240 ft</td></tr>
      <tr><td>Bluefin 11</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>277 ft</td></tr>
      <tr><td>Cormorant 11</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>314 ft</td></tr>
      <tr><td>Dauntless 11</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>351 ft</td></tr>
      <tr><td>Ember 11</td><td>Barge</td><td>Tampa</td><td>1970</td><td>388 ft</td></tr>
      <tr><td>Fathom 11</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>425 ft</td></tr>
      <tr><td>Gale 11</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>462 ft</td></tr>
      <tr><td>Halyard 11</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>499 ft</td></tr>
      <tr><td>Ironside 11</td><td>Tug</td><td>Galveston</td><td>2022</td><td>536 ft</td></tr>
      <tr><td>Juniper 11</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>573 ft</td></tr>
      <tr><td>Kestrel 11</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>610 ft</td></tr>
      <tr><td>Lodestar 11</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>647 ft</td></tr>
      <tr><td>Mistral 11</td><td>Barge</td><td>Tampa</td><td>2008</td><td>684 ft</td></tr>
      <tr><td>Nautilus 11</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>721 ft</td></tr>
      <tr><td>Osprey 11</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>758 ft</td></tr>
      <tr><td>Pelican 11</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>795 ft</td></tr>
      <tr><td>Quarterdeck 11</td><td>Tug</td><td>Galveston</td><td>1994</td><td>832 ft</td></tr>
      <tr><td>Riptide 11</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>869 ft</td></tr>
      <tr><td>Sextant 11</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>906 ft</td></tr>
      <tr><td>Tern 11</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>43 ft</td></tr>
      <tr><td>Albatross 12</td><td>Barge</td><td>Tampa</td><td>1980</td><td>80 ft</td></tr>
      <tr><td>Bluefin 12</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>117 ft</td></tr>
      <tr><td>Cormorant 12</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>154 ft</td></tr>
      <tr><td>Dauntless 12</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>191 ft</td></tr>
      <tr><td>Ember 12</td><td>Tug</td><td>Galveston</td><td>1966</td><td>228 ft</td></tr>
      <tr><td>Fathom 12</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>265 ft</td></tr>
      <tr><td>Gale 12</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>302 ft</td></tr>
      <tr><td>Halyard 12</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>339 ft</td></tr>
      <tr><td>Ironside 12</td><td>Barge</td><td>Tampa</td><td>2018</td><td>376 ft</td></tr>
      <tr><td>Juniper 12</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>413 ft</td></tr>
      <tr><td>Kestrel 12</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>450 ft</td></tr>
      <tr><td>Lodestar 12</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>487 ft</td></tr>
      <tr><td>Mistral 12</td><td>Tug</td><td>Galveston</td><td>2004</td><td>524 ft</td></tr>
      <tr><td>Nautilus 12</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>561 ft</td></tr>
      <tr><td>Osprey 12</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>598 ft</td></tr>
      <tr><td>Pelican 12</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>635 ft</td></tr>
      <tr><td>Quarterdeck 12</td><td>Barge</td><td>Tampa</td><td>1990</td><td>672 ft</td></tr>
      <tr><td>Riptide 12</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>709 ft</td></tr>
      <tr><td>Sextant 12</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>746 ft</td></tr>
      <tr><td>Tern 12</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>783 ft</td></tr>
      <tr><td>Albatross 13</td><td>Tug</td><td>Galveston</td><td>1976</td><td>820 ft</td></tr>
      <tr><td>Bluefin 13</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>857 ft</td></tr>
      <tr><td>Cormorant 13</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>894 ft</td></tr>
      <tr><td>Dauntless 13</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>931 ft</td></tr>
      <tr><td>Ember 13</td><td>Barge</td><td>Tampa</td><td>1962</td><td>68 ft</td></tr>
      <tr><td>Fathom 13</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>105 ft</td></tr>
      <tr><td>Gale 13</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>142 ft</td></tr>
      <tr><td>Halyard 13</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>179 ft</td></tr>
      <tr><td>Ironside 13</td><td>Tug</td><td>Galveston</td><td>2014</td><td>216 ft</td></tr>
      <tr><td>Juniper 13</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>253 ft</td></tr>
      <tr><td>Kestrel 13</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>290 ft</td></tr>
      <tr><td>Lodestar 13</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>327 ft</td></tr>
      <tr><td>Mistral 13</td><td>Barge</td><td>Tampa</td><td>2000</td><td>364 ft</td></tr>
      <tr><td>Nautilus 13</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>401 ft</td></tr>
      <tr><td>Osprey 13</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>438 ft</td></tr>
      <tr><td>Pelican 13</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>475 ft</td></tr>
      <tr><td>Quarterdeck 13</td><td>Tug</td><td>Galveston</td><td>1986</td><td>512 ft</td></tr>
      <tr><td>Riptide 13</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>549 ft</td></tr>
      <tr><td>Sextant 13</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>586 ft</td></tr>
      <tr><td>Tern 13</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>623 ft</td></tr>
      <tr><td>Albatross 14</td><td>Barge</td><td>Tampa</td><td>1972</td><td>660 ft</td></tr>
      <tr><td>Bluefin 14</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>697 ft</td></tr>
      <tr><td>Cormorant 14</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>734 ft</td></tr>
      <tr><td>Dauntless 14</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>771 ft</td></tr>
      <tr><td>Ember 14</td><td>Tug</td><td>Galveston</td><td>1958</td><td>808 ft</td></tr>
      <tr><td>Fathom 14</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>845 ft</td></tr>
      <tr><td>Gale 14</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>882 ft</td></tr>
      <tr><td>Halyard 14</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>919 ft</td></tr>
      <tr><td>Ironside 14</td><td>Barge</td><td>Tampa</td><td>2010</td><td>56 ft</td></tr>
      <tr><td>Juniper 14</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>93 ft</td></tr>
      <tr><td>Kestrel 14</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>130 ft</td></tr>
      <tr><td>Lodestar 14</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>167 ft</td></tr>
      <tr><td>Mistral 14</td><td>Tug</td><td>Galveston</td><td>1996</td><td>204 ft</td></tr>
      <tr><td>Nautilus 14</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>241 ft</td></tr>
      <tr><td>Osprey 14</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>278 ft</td></tr>
      <tr><td>Pelican 14</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>315 ft</td></tr>
      <tr><td>Quarterdeck 14</td><td>Barge</td><td>Tampa</td><td>1982</td><td>352 ft</td></tr>
      <tr><td>Riptide 14</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>389 ft</td></tr>
      <tr><td>Sextant 14</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>426 ft</td></tr>
      <tr><td>Tern 14</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>463 ft</td></tr>
      <tr><td>Albatross 15</td><td>Tug</td><td>Galveston</td><td>1968</td><td>500 ft</td></tr>
      <tr><td>Bluefin 15</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>537 ft</td></tr>
      <tr><td>Cormorant 15</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>574 ft</td></tr>
      <tr><td>Dauntless 15</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>611 ft</td></tr>
      <tr><td>Ember 15</td><td>Barge</td><td>Tampa</td><td>2020</td><td>648 ft</td></tr>
      <tr><td>Fathom 15</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>685 ft</td></tr>
      <tr><td>Gale 15</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>722 ft</td></tr>
      <tr><td>Halyard 15</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>759 ft</td></tr>
      <tr><td>Ironside 15</td><td>Tug</td><td>Galveston</td><td>2006</td><td>796 ft</td></tr>
      <tr><td>Juniper 15</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>833 ft</td></tr>
      <tr><td>Kestrel 15</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>870 ft</td></tr>
      <tr><td>Lodestar 15</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>907 ft</td></tr>
      <tr><td>Mistral 15</td><td>Barge</td><td>Tampa</td><td>1992</td><td>44 ft</td></tr>
      <tr><td>Nautilus 15</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>81 ft</td></tr>
      <tr><td>Osprey 15</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>118 ft</td></tr>
      <tr><td>Pelican 15</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>155 ft</td></tr>
      <tr><td>Quarterdeck 15</td><td>Tug</td><td>Galveston</td><td>1978</td><td>192 ft</td></tr>
      <tr><td>Riptide 15</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>229 ft</td></tr>
      <tr><td>Sextant 15</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>266 ft</td></tr>
      <tr><td>Tern 15</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>303 ft</td></tr>
      <tr><td>Albatross 16</td><td>Barge</td><td>Tampa</td><td>1964</td><td>340 ft</td></tr>
      <tr><td>Bluefin 16</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>377 ft</td></tr>
      <tr><td>Cormorant 16</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>414 ft</td></tr>
      <tr><td>Dauntless 16</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>451 ft</td></tr>
      <tr><td>Ember 16</td><td>Tug</td><td>Galveston</td><td>2016</td><td>488 ft</td></tr>
      <tr><td>Fathom 16</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>525 ft</td></tr>
      <tr><td>Gale 16</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>562 ft</td></tr>
      <tr><td>Halyard 16</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>599 ft</td></tr>
      <tr><td>Ironside 16</td><td>Barge</td><td>Tampa</td><td>2002</td><td>636 ft</td></tr>
      <tr><td>Juniper 16</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>673 ft</td></tr>
      <tr><td>Kestrel 16</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>710 ft</td></tr>
      <tr><td>Lodestar 16</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>747 ft</td></tr>
      <tr><td>Mistral 16</td><td>Tug</td><td>Galveston</td><td>1988</td><td>784 ft</td></tr>
      <tr><td>Nautilus 16</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>821 ft</td></tr>
      <tr><td>Osprey 16</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>858 ft</td></tr>
      <tr><td>Pelican 16</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>895 ft</td></tr>
      <tr><td>Quarterdeck 16</td><td>Barge</td><td>Tampa</td><td>1974</td><td>932 ft</td></tr>
      <tr><td>Riptide 16</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>69 ft</td></tr>
      <tr><td>Sextant 16</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>106 ft</td></tr>
      <tr><td>Tern 16</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>143 ft</td></tr>
      <tr><td>Albatross 17</td><td>Tug</td><td>Galveston</td><td>1960</td><td>180 ft</td></tr>
      <tr><td>Bluefin 17</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>217 ft</td></tr>
      <tr><td>Cormorant 17</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>254 ft</td></tr>
      <tr><td>Dauntless 17</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>291 ft</td></tr>
      <tr><td>Ember 17</td><td>Barge</td><td>Tampa</td><td>2012</td><td>328 ft</td></tr>
      <tr><td>Fathom 17</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>365 ft</td></tr>
      <tr><td>Gale 17</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>402 ft</td></tr>
      <tr><td>Halyard 17</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>439 ft</td></tr>
      <tr><td>Ironside 17</td><td>Tug</td><td>Galveston</td><td>1998</td><td>476 ft</td></tr>
      <tr><td>Juniper 17</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>513 ft</td></tr>
      <tr><td>Kestrel 17</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>550 ft</td></tr>
      <tr><td>Lodestar 17</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>587 ft</td></tr>
      <tr><td>Mistral 17</td><td>Barge</td><td>Tampa</td><td>1984</td><td>624 ft</td></tr>
      <tr><td>Nautilus 17</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>661 ft</td></tr>
      <tr><td>Osprey 17</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>698 ft</td></tr>
      <tr><td>Pelican 17</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>735 ft</td></tr>
      <tr><td>Quarterdeck 17</td><td>Tug</td><td>Galveston</td><td>1970</td><td>772 ft</td></tr>
      <tr><td>Riptide 17</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>809 ft</td></tr>
      <tr><td>Sextant 17</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>846 ft</td></tr>
      <tr><td>Tern 17</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>883 ft</td></tr>
      <tr><td>Albatross 18</td><td>Barge</td><td>Tampa</td><td>2022</td><td>920 ft</td></tr>
      <tr><td>Bluefin 18</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>57 ft</td></tr>
      <tr><td>Cormorant 18</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>94 ft</td></tr>
      <tr><td>Dauntless 18</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>131 ft</td></tr>
      <tr><td>Ember 18</td><td>Tug</td><td>Galveston</td><td>2008</td><td>168 ft</td></tr>
      <tr><td>Fathom 18</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>205 ft</td></tr>
      <tr><td>Gale 18</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>242 ft</td></tr>
      <tr><td>Halyard 18</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>279 ft</td></tr>
      <tr><td>Ironside 18</td><td>Barge</td><td>Tampa</td><td>1994</td><td>316 ft</td></tr>
      <tr><td>Juniper 18</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>353 ft</td></tr>
      <tr><td>Kestrel 18</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>390 ft</td></tr>
      <tr><td>Lodestar 18</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>427 ft</td></tr>
      <tr><td>Mistral 18</td><td>Tug</td><td>Galveston</td><td>1980</td><td>464 ft</td></tr>
      <tr><td>Nautilus 18</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>501 ft</td></tr>
      <tr><td>Osprey 18</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>538 ft</td></tr>
      <tr><td>Pelican 18</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>575 ft</td></tr>
      <tr><td>Quarterdeck 18</td><td>Barge</td><td>Tampa</td><td>1966</td><td>612 ft</td></tr>
      <tr><td>Riptide 18</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>649 ft</td></tr>
      <tr><td>Sextant 18</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>686 ft</td></tr>
      <tr><td>Tern 18</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>723 ft</td></tr>
      <tr><td>Albatross 19</td><td>Tug</td><td>Galveston</td><td>2018</td><td>760 ft</td></tr>
      <tr><td>Bluefin 19</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>797 ft</td></tr>
      <tr><td>Cormorant 19</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>834 ft</td></tr>
      <tr><td>Dauntless 19</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>871 ft</td></tr>
      <tr><td>Ember 19</td><td>Barge</td><td>Tampa</td><td>2004</td><td>908 ft</td></tr>
      <tr><td>Fathom 19</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>45 ft</td></tr>
      <tr><td>Gale 19</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>82 ft</td></tr>
      <tr><td>Halyard 19</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>119 ft</td></tr>
      <tr><td>Ironside 19</td><td>Tug</td><td>Galveston</td><td>1990</td><td>156 ft</td></tr>
      <tr><td>Juniper 19</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>193 ft</td></tr>
      <tr><td>Kestrel 19</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>230 ft</td></tr>
      <tr><td>Lodestar 19</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>267 ft</td></tr>
      <tr><td>Mistral 19</td><td>Barge</td><td>Tampa</td><td>1976</td><td>304 ft</td></tr>
      <tr><td>Nautilus 19</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>341 ft</td></tr>
      <tr><td>Osprey 19</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>378 ft</td></tr>
      <tr><td>Pelican 19</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>415 ft</td></tr>
      <tr><td>Quarterdeck 19</td><td>Tug</td><td>Galveston</td><td>1962</td><td>452 ft</td></tr>
      <tr><td>Riptide 19</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>489 ft</td></tr>
      <tr><td>Sextant 19</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>526 ft</td></tr>
      <tr><td>Tern 19</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>563 ft</td></tr>
      <tr><td>Albatross 20</td><td>Barge</td><td>Tampa</td><td>2014</td><td>600 ft</td></tr>
      <tr><td>Bluefin 20</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>637 ft</td></tr>
      <tr><td>Cormorant 20</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>674 ft</td></tr>
      <tr><td>Dauntless 20</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>711 ft</td></tr>
      <tr><td>Ember 20</td><td>Tug</td><td>Galveston</td><td>2000</td><td>748 ft</td></tr>
      <tr><td>Fathom 20</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>785 ft</td></tr>
      <tr><td>Gale 20</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>822 ft</td></tr>
      <tr><td>Halyard 20</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>859 ft</td></tr>
      <tr><td>Ironside 20</td><td>Barge</td><td>Tampa</td><td>1986</td><td>896 ft</td></tr>
      <tr><td>Juniper 20</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>933 ft</td></tr>
      <tr><td>Kestrel 20</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>70 ft</td></tr>
      <tr><td>Lodestar 20</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>107 ft</td></tr>
      <tr><td>Mistral 20</td><td>Tug</td><td>Galveston</td><td>1972</td><td>144 ft</td></tr>
      <tr><td>Nautilus 20</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>181 ft</td></tr>
      <tr><td>Osprey 20</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>218 ft</td></tr>
      <tr><td>Pelican 20</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>255 ft</td></tr>
      <tr><td>Quarterdeck 20</td><td>Barge</td><td>Tampa</td><td>1958</td><td>292 ft</td></tr>
      <tr><td>Riptide 20</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>329 ft</td></tr>
      <tr><td>Sextant 20</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>366 ft</td></tr>
      <tr><td>Tern 20</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>403 ft</td></tr>
      <tr><td>Albatross 21</td><td>Tug</td><td>Galveston</td><td>2010</td><td>440 ft</td></tr>
      <tr><td>Bluefin 21</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>477 ft</td></tr>
      <tr><td>Cormorant 21</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>514 ft</td></tr>
      <tr><td>Dauntless 21</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>551 ft</td></tr>
      <tr><td>Ember 21</td><td>Barge</td><td>Tampa</td><td>1996</td><td>588 ft</td></tr>
      <tr><td>Fathom 21</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>625 ft</td></tr>
      <tr><td>Gale 21</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>662 ft</td></tr>
      <tr><td>Halyard 21</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>699 ft</td></tr>
      <tr><td>Ironside 21</td><td>Tug</td><td>Galveston</td><td>1982</td><td>736 ft</td></tr>
      <tr><td>Juniper 21</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>773 ft</td></tr>
      <tr><td>Kestrel 21</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>810 ft</td></tr>
      <tr><td>Lodestar 21</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>847 ft</td></tr>
      <tr><td>Mistral 21</td><td>Barge</td><td>Tampa</td><td>1968</td><td>884 ft</td></tr>
      <tr><td>Nautilus 21</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>921 ft</td></tr>
      <tr><td>Osprey 21</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>58 ft</td></tr>
      <tr><td>Pelican 21</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>95 ft</td></tr>
      <tr><td>Quarterdeck 21</td><td>Tug</td><td>Galveston</td><td>2020</td><td>132 ft</td></tr>
      <tr><td>Riptide 21</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>169 ft</td></tr>
      <tr><td>Sextant 21</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>206 ft</td></tr>
      <tr><td>Tern 21</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>243 ft</td></tr>
      <tr><td>Albatross 22</td><td>Barge</td><td>Tampa</td><td>2006</td><td>280 ft</td></tr>
      <tr><td>Bluefin 22</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>317 ft</td></tr>
      <tr><td>Cormorant 22</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>354 ft</td></tr>
      <tr><td>Dauntless 22</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>391 ft</td></tr>
      <tr><td>Ember 22</td><td>Tug</td><td>Galveston</td><td>1992</td><td>428 ft</td></tr>
      <tr><td>Fathom 22</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>465 ft</td></tr>
      <tr><td>Gale 22</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>502 ft</td></tr>
      <tr><td>Halyard 22</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>539 ft</td></tr>
      <tr><td>Ironside 22</td><td>Barge</td><td>Tampa</td><td>1978</td><td>576 ft</td></tr>
      <tr><td>Juniper 22</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>613 ft</td></tr>
      <tr><td>Kestrel 22</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>650 ft</td></tr>
      <tr><td>Lodestar 22</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>687 ft</td></tr>
      <tr><td>Mistral 22</td><td>Tug</td><td>Galveston</td><td>1964</td><td>724 ft</td></tr>
      <tr><td>Nautilus 22</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>761 ft</td></tr>
      <tr><td>Osprey 22</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>798 ft</td></tr>
      <tr><td>Pelican 22</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>835 ft</td></tr>
      <tr><td>Quarterdeck 22</td><td>Barge</td><td>Tampa</td><td>2016</td><td>872 ft</td></tr>
      <tr><td>Riptide 22</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>909 ft</td></tr>
      <tr><td>Sextant 22</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>46 ft</td></tr>
      <tr><td>Tern 22</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>83 ft</td></tr>
      <tr><td>Albatross 23</td><td>Tug</td><td>Galveston</td><td>2002</td><td>120 ft</td></tr>
      <tr><td>Bluefin 23</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>157 ft</td></tr>
      <tr><td>Cormorant 23</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>194 ft</td></tr>
      <tr><td>Dauntless 23</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>231 ft</td></tr>
      <tr><td>Ember 23</td><td>Barge</td><td>Tampa</td><td>1988</td><td>268 ft</td></tr>
      <tr><td>Fathom 23</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>305 ft</td></tr>
      <tr><td>Gale 23</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>342 ft</td></tr>
      <tr><td>Halyard 23</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>379 ft</td></tr>
      <tr><td>Ironside 23</td><td>Tug</td><td>Galveston</td><td>1974</td><td>416 ft</td></tr>
      <tr><td>Juniper 23</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>453 ft</td></tr>
      <tr><td>Kestrel 23</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>490 ft</td></tr>
      <tr><td>Lodestar 23</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>527 ft</td></tr>
      <tr><td>Mistral 23</td><td>Barge</td><td>Tampa</td><td>1960</td><td>564 ft</td></tr>
      <tr><td>Nautilus 23</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>601 ft</td></tr>
      <tr><td>Osprey 23</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>638 ft</td></tr>
      <tr><td>Pelican 23</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>675 ft</td></tr>
      <tr><td>Quarterdeck 23</td><td>Tug</td><td>Galveston</td><td>2012</td><td>712 ft</td></tr>
      <tr><td>Riptide 23</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>749 ft</td></tr>
      <tr><td>Sextant 23</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>786 ft</td></tr>
      <tr><td>Tern 23</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>823 ft</td></tr>
      <tr><td>Albatross 24</td><td>Barge</td><td>Tampa</td><td>1998</td><td>860 ft</td></tr>
      <tr><td>Bluefin 24</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>897 ft</td></tr>
      <tr><td>Cormorant 24</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>934 ft</td></tr>
      <tr><td>Dauntless 24</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>71 ft</td></tr>
      <tr><td>Ember 24</td><td>Tug</td><td>Galveston</td><td>1984</td><td>108 ft</td></tr>
      <tr><td>Fathom 24</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>145 ft</td></tr>
      <tr><td>Gale 24</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>182 ft</td></tr>
      <tr><td>Halyard 24</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>219 ft</td></tr>
      <tr><td>Ironside 24</td><td>Barge</td><td>Tampa</td><td>1970</td><td>256 ft</td></tr>
      <tr><td>Juniper 24</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>293 ft</td></tr>
      <tr><td>Kestrel 24</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>330 ft</td></tr>
      <tr><td>Lodestar 24</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>367 ft</td></tr>
      <tr><td>Mistral 24</td><td>Tug</td><td>Galveston</td><td>2022</td><td>404 ft</td></tr>
      <tr><td>Nautilus 24</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>441 ft</td></tr>
      <tr><td>Osprey 24</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>478 ft</td></tr>
      <tr><td>Pelican 24</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>515 ft</td></tr>
      <tr><td>Quarterdeck 24</td><td>Barge</td><td>Tampa</td><td>2008</td><td>552 ft</td></tr>
      <tr><td>Riptide 24</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>589 ft</td></tr>
      <tr><td>Sextant 24</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>626 ft</td></tr>
      <tr><td>Tern 24</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>663 ft</td></tr>
      <tr><td>Albatross 25</td><td>Tug</td><td>Galveston</td><td>1994</td><td>700 ft</td></tr>
      <tr><td>Bluefin 25</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>737 ft</td></tr>
      <tr><td>Cormorant 25</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>774 ft</td></tr>
      <tr><td>Dauntless 25</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>811 ft</td></tr>
      <tr><td>Ember 25</td><td>Barge</td><td>Tampa</td><td>1980</td><td>848 ft</td></tr>
      <tr><td>Fathom 25</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>885 ft</td></tr>
      <tr><td>Gale 25</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>922 ft</td></tr>
      <tr><td>Halyard 25</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>59 ft</td></tr>
      <tr><td>Ironside 25</td><td>Tug</td><td>Galveston</td><td>1966</td><td>96 ft</td></tr>
      <tr><td>Juniper 25</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>133 ft</td></tr>
      <tr><td>Kestrel 25</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>170 ft</td></tr>
      <tr><td>Lodestar 25</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>207 ft</td></tr>
      <tr><td>Mistral 25</td><td>Barge</td><td>Tampa</td><td>2018</td><td>244 ft</td></tr>
      <tr><td>Nautilus 25</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>281 ft</td></tr>
      <tr><td>Osprey 25</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>318 ft</td></tr>
      <tr><td>Pelican 25</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>355 ft</td></tr>
      <tr><td>Quarterdeck 25</td><td>Tug</td><td>Galveston</td><td>2004</td><td>392 ft</td></tr>
      <tr><td>Riptide 25</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>429 ft</td></tr>
      <tr><td>Sextant 25</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>466 ft</td></tr>
      <tr><td>Tern 25</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>503 ft</td></tr>
      <tr><td>Albatross 26</td><td>Barge</td><td>Tampa</td><td>1990</td><td>540 ft</td></tr>
      <tr><td>Bluefin 26</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>577 ft</td></tr>
      <tr><td>Cormorant 26</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>614 ft</td></tr>
      <tr><td>Dauntless 26</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>651 ft</td></tr>
      <tr><td>Ember 26</td><td>Tug</td><td>Galveston</td><td>1976</td><td>688 ft</td></tr>
      <tr><td>Fathom 26</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>725 ft</td></tr>
      <tr><td>Gale 26</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>762 ft</td></tr>
      <tr><td>Halyard 26</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>799 ft</td></tr>
      <tr><td>Ironside 26</td><td>Barge</td><td>Tampa</td><td>1962</td><td>836 ft</td></tr>
      <tr><td>Juniper 26</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>873 ft</td></tr>
      <tr><td>Kestrel 26</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>910 ft</td></tr>
      <tr><td>Lodestar 26</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>47 ft</td></tr>
      <tr><td>Mistral 26</td><td>Tug</td><td>Galveston</td><td>2014</td><td>84 ft</td></tr>
      <tr><td>Nautilus 26</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>121 ft</td></tr>
      <tr><td>Osprey 26</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>158 ft</td></tr>
      <tr><td>Pelican 26</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>195 ft</td></tr>
      <tr><td>Quarterdeck 26</td><td>Barge</td><td>Tampa</td><td>2000</td><td>232 ft</td></tr>
      <tr><td>Riptide 26</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>269 ft</td></tr>
      <tr><td>Sextant 26</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>306 ft</td></tr>
      <tr><td>Tern 26</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>343 ft</td></tr>
      <tr><td>Albatross 27</td><td>Tug</td><td>Galveston</td><td>1986</td><td>380 ft</td></tr>
      <tr><td>Bluefin 27</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>417 ft</td></tr>
      <tr><td>Cormorant 27</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>454 ft</td></tr>
      <tr><td>Dauntless 27</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>491 ft</td></tr>
      <tr><td>Ember 27</td><td>Barge</td><td>Tampa</td><td>1972</td><td>528 ft</td></tr>
      <tr><td>Fathom 27</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>565 ft</td></tr>
      <tr><td>Gale 27</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>602 ft</td></tr>
      <tr><td>Halyard 27</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>639 ft</td></tr>
      <tr><td>Ironside 27</td><td>Tug</td><td>Galveston</td><td>1958</td><td>676 ft</td></tr>
      <tr><td>Juniper 27</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>713 ft</td></tr>
      <tr><td>Kestrel 27</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>750 ft</td></tr>
      <tr><td>Lodestar 27</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>787 ft</td></tr>
      <tr><td>Mistral 27</td><td>Barge</td><td>Tampa</td><td>2010</td><td>824 ft</td></tr>
      <tr><td>Nautilus 27</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>861 ft</td></tr>
      <tr><td>Osprey 27</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>898 ft</td></tr>
      <tr><td>Pelican 27</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>935 ft</td></tr>
      <tr><td>Quarterdeck 27</td><td>Tug</td><td>Galveston</td><td>1996</td><td>72 ft</td></tr>
      <tr><td>Riptide 27</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>109 ft</td></tr>
      <tr><td>Sextant 27</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>146 ft</td></tr>
      <tr><td>Tern 27</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>183 ft</td></tr>
      <tr><td>Albatross 28</td><td>Barge</td><td>Tampa</td><td>1982</td><td>220 ft</td></tr>
      <tr><td>Bluefin 28</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>257 ft</td></tr>
      <tr><td>Cormorant 28</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>294 ft</td></tr>
      <tr><td>Dauntless 28</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>331 ft</td></tr>
      <tr><td>Ember 28</td><td>Tug</td><td>Galveston</td><td>1968</td><td>368 ft</td></tr>
      <tr><td>Fathom 28</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>405 ft</td></tr>
      <tr><td>Gale 28</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>442 ft</td></tr>
      <tr><td>Halyard 28</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>479 ft</td></tr>
      <tr><td>Ironside 28</td><td>Barge</td><td>Tampa</td><td>2020</td><td>516 ft</td></tr>
      <tr><td>Juniper 28</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>553 ft</td></tr>
      <tr><td>Kestrel 28</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>590 ft</td></tr>
      <tr><td>Lodestar 28</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>627 ft</td></tr>
      <tr><td>Mistral 28</td><td>Tug</td><td>Galveston</td><td>2006</td><td>664 ft</td></tr>
      <tr><td>Nautilus 28</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>701 ft</td></tr>
      <tr><td>Osprey 28</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>738 ft</td></tr>
      <tr><td>Pelican 28</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>775 ft</td></tr>
      <tr><td>Quarterdeck 28</td><td>Barge</td><td>Tampa</td><td>1992</td><td>812 ft</td></tr>
      <tr><td>Riptide 28</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>849 ft</td></tr>
      <tr><td>Sextant 28</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>886 ft</td></tr>
      <tr><td>Tern 28</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>923 ft</td></tr>
      <tr><td>Albatross 29</td><td>Tug</td><td>Galveston</td><td>1978</td><td>60 ft</td></tr>
      <tr><td>Bluefin 29</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>97 ft</td></tr>
      <tr><td>Cormorant 29</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>134 ft</td></tr>
      <tr><td>Dauntless 29</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>171 ft</td></tr>
      <tr><td>Ember 29</td><td>Barge</td><td>Tampa</td><td>1964</td><td>208 ft</td></tr>
      <tr><td>Fathom 29</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>245 ft</td></tr>
      <tr><td>Gale 29</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>282 ft</td></tr>
      <tr><td>Halyard 29</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>319 ft</td></tr>
      <tr><td>Ironside 29</td><td>Tug</td><td>Galveston</td><td>2016</td><td>356 ft</td></tr>
      <tr><td>Juniper 29</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>393 ft</td></tr>
      <tr><td>Kestrel 29</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>430 ft</td></tr>
      <tr><td>Lodestar 29</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>467 ft</td></tr>
      <tr><td>Mistral 29</td><td>Barge</td><td>Tampa</td><td>2002</td><td>504 ft</td></tr>
      <tr><td>Nautilus 29</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>541 ft</td></tr>
      <tr><td>Osprey 29</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>578 ft</td></tr>
      <tr><td>Pelican 29</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>615 ft</td></tr>
      <tr><td>Quarterdeck 29</td><td>Tug</td><td>Galveston</td><td>1988</td><td>652 ft</td></tr>
      <tr><td>Riptide 29</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>689 ft</td></tr>
      <tr><td>Sextant 29</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>726 ft</td></tr>
      <tr><td>Tern 29</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>763 ft</td></tr>
      <tr><td>Albatross 30</td><td>Barge</td><td>Tampa</td><td>1974</td><td>800 ft</td></tr>
      <tr><td>Bluefin 30</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>837 ft</td></tr>
      <tr><td>Cormorant 30</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>874 ft</td></tr>
      <tr><td>Dauntless 30</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>911 ft</td></tr>
      <tr><td>Ember 30</td><td>Tug</td><td>Galveston</td><td>1960</td><td>48 ft</td></tr>
      <tr><td>Fathom 30</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>85 ft</td></tr>
      <tr><td>Gale 30</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>122 ft</td></tr>
      <tr><td>Halyard 30</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>159 ft</td></tr>
      <tr><td>Ironside 30</td><td>Barge</td><td>Tampa</td><td>2012</td><td>196 ft</td></tr>
      <tr><td>Juniper 30</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>233 ft</td></tr>
      <tr><td>Kestrel 30</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>270 ft</td></tr>
      <tr><td>Lodestar 30</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>307 ft</td></tr>
      <tr><td>Mistral 30</td><td>Tug</td><td>Galveston</td><td>1998</td><td>344 ft</td></tr>
      <tr><td>Nautilus 30</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>381 ft</td></tr>
      <tr><td>Osprey 30</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>418 ft</td></tr>
      <tr><td>Pelican 30</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>455 ft</td></tr>
      <tr><td>Quarterdeck 30</td><td>Barge</td><td>Tampa</td><td>1984</td><td>492 ft</td></tr>
      <tr><td>Riptide 30</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>529 ft</td></tr>
      <tr><td>Sextant 30</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>566 ft</td></tr>
      <tr><td>Tern 30</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>603 ft</td></tr>
      <tr><td>Albatross 31</td><td>Tug</td><td>Galveston</td><td>1970</td><td>640 ft</td></tr>
      <tr><td>Bluefin 31</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>677 ft</td></tr>
      <tr><td>Cormorant 31</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>714 ft</td></tr>
      <tr><td>Dauntless 31</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>751 ft</td></tr>
      <tr><td>Ember 31</td><td>Barge</td><td>Tampa</td><td>2022</td><td>788 ft</td></tr>
      <tr><td>Fathom 31</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>825 ft</td></tr>
      <tr><td>Gale 31</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>862 ft</td></tr>
      <tr><td>Halyard 31</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>899 ft</td></tr>
      <tr><td>Ironside 31</td><td>Tug</td><td>Galveston</td><td>2008</td><td>936 ft</td></tr>
      <tr><td>Juniper 31</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>73 ft</td></tr>
      <tr><td>Kestrel 31</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>110 ft</td></tr>
      <tr><td>Lodestar 31</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>147 ft</td></tr>
      <tr><td>Mistral 31</td><td>Barge</td><td>Tampa</td><td>1994</td><td>184 ft</td></tr>
      <tr><td>Nautilus 31</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>221 ft</td></tr>
      <tr><td>Osprey 31</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>258 ft</td></tr>
      <tr><td>Pelican 31</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>295 ft</td></tr>
      <tr><td>Quarterdeck 31</td><td>Tug</td><td>Galveston</td><td>1980</td><td>332 ft</td></tr>
      <tr><td>Riptide 31</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>369 ft</td></tr>
      <tr><td>Sextant 31</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>406 ft</td></tr>
      <tr><td>Tern 31</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>443 ft</td></tr>
      <tr><td>Albatross 32</td><td>Barge</td><td>Tampa</td><td>1966</td><td>480 ft</td></tr>
      <tr><td>Bluefin 32</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>517 ft</td></tr>
      <tr><td>Cormorant 32</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>554 ft</td></tr>
      <tr><td>Dauntless 32</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>591 ft</td></tr>
      <tr><td>Ember 32</td><td>Tug</td><td>Galveston</td><td>2018</td><td>628 ft</td></tr>
      <tr><td>Fathom 32</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>665 ft</td></tr>
      <tr><td>Gale 32</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>702 ft</td></tr>
      <tr><td>Halyard 32</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>739 ft</td></tr>
      <tr><td>Ironside 32</td><td>Barge</td><td>Tampa</td><td>2004</td><td>776 ft</td></tr>
      <tr><td>Juniper 32</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>813 ft</td></tr>
      <tr><td>Kestrel 32</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>850 ft</td></tr>
      <tr><td>Lodestar 32</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>887 ft</td></tr>
      <tr><td>Mistral 32</td><td>Tug</td><td>Galveston</td><td>1990</td><td>924 ft</td></tr>
      <tr><td>Nautilus 32</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>61 ft</td></tr>
      <tr><td>Osprey 32</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>98 ft</td></tr>
      <tr><td>Pelican 32</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>135 ft</td></tr>
      <tr><td>Quarterdeck 32</td><td>Barge</td><td>Tampa</td><td>1976</td><td>172 ft</td></tr>
      <tr><td>Riptide 32</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>209 ft</td></tr>
      <tr><td>Sextant 32</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>246 ft</td></tr>
      <tr><td>Tern 32</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>283 ft</td></tr>
      <tr><td>Albatross 33</td><td>Tug</td><td>Galveston</td><td>1962</td><td>320 ft</td></tr>
      <tr><td>Bluefin 33</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>357 ft</td></tr>
      <tr><td>Cormorant 33</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>394 ft</td></tr>
      <tr><td>Dauntless 33</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>431 ft</td></tr>
      <tr><td>Ember 33</td><td>Barge</td><td>Tampa</td><td>2014</td><td>468 ft</td></tr>
      <tr><td>Fathom 33</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>505 ft</td></tr>
      <tr><td>Gale 33</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>542 ft</td></tr>
      <tr><td>Halyard 33</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>579 ft</td></tr>
      <tr><td>Ironside 33</td><td>Tug</td><td>Galveston</td><td>2000</td><td>616 ft</td></tr>
      <tr><td>Juniper 33</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>653 ft</td></tr>
      <tr><td>Kestrel 33</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>690 ft</td></tr>
      <tr><td>Lodestar 33</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>727 ft</td></tr>
      <tr><td>Mistral 33</td><td>Barge</td><td>Tampa</td><td>1986</td><td>764 ft</td></tr>
      <tr><td>Nautilus 33</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>801 ft</td></tr>
      <tr><td>Osprey 33</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>838 ft</td></tr>
      <tr><td>Pelican 33</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>875 ft</td></tr>
      <tr><td>Quarterdeck 33</td><td>Tug</td><td>Galveston</td><td>1972</td><td>912 ft</td></tr>
      <tr><td>Riptide 33</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>49 ft</td></tr>
      <tr><td>Sextant 33</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>86 ft</td></tr>
      <tr><td>Tern 33</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>123 ft</td></tr>
      <tr><td>Albatross 34</td><td>Barge</td><td>Tampa</td><td>1958</td><td>160 ft</td></tr>
      <tr><td>Bluefin 34</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>197 ft</td></tr>
      <tr><td>Cormorant 34</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>234 ft</td></tr>
      <tr><td>Dauntless 34</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>271 ft</td></tr>
      <tr><td>Ember 34</td><td>Tug</td><td>Galveston</td><td>2010</td><td>308 ft</td></tr>
      <tr><td>Fathom 34</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>345 ft</td></tr>
      <tr><td>Gale 34</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>382 ft</td></tr>
      <tr><td>Halyard 34</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>419 ft</td></tr>
      <tr><td>Ironside 34</td><td>Barge</td><td>Tampa</td><td>1996</td><td>456 ft</td></tr>
      <tr><td>Juniper 34</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>493 ft</td></tr>
      <tr><td>Kestrel 34</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>530 ft</td></tr>
      <tr><td>Lodestar 34</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>567 ft</td></tr>
      <tr><td>Mistral 34</td><td>Tug</td><td>Galveston</td><td>1982</td><td>604 ft</td></tr>
      <tr><td>Nautilus 34</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>641 ft</td></tr>
      <tr><td>Osprey 34</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>678 ft</td></tr>
      <tr><td>Pelican 34</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>715 ft</td></tr>
      <tr><td>Quarterdeck 34</td><td>Barge</td><td>Tampa</td><td>1968</td><td>752 ft</td></tr>
      <tr><td>Riptide 34</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>789 ft</td></tr>
      <tr><td>Sextant 34</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>826 ft</td></tr>
      <tr><td>Tern 34</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>863 ft</td></tr>
      <tr><td>Albatross 35</td><td>Tug</td><td>Galveston</td><td>2020</td><td>900 ft</td></tr>
      <tr><td>Bluefin 35</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>937 ft</td></tr>
      <tr><td>Cormorant 35</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>74 ft</td></tr>
      <tr><td>Dauntless 35</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>111 ft</td></tr>
      <tr><td>Ember 35</td><td>Barge</td><td>Tampa</td><td>2006</td><td>148 ft</td></tr>
      <tr><td>Fathom 35</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>185 ft</td></tr>
      <tr><td>Gale 35</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>222 ft</td></tr>
      <tr><td>Halyard 35</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>259 ft</td></tr>
      <tr><td>Ironside 35</td><td>Tug</td><td>Galveston</td><td>1992</td><td>296 ft</td></tr>
      <tr><td>Juniper 35</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>333 ft</td></tr>
      <tr><td>Kestrel 35</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>370 ft</td></tr>
      <tr><td>Lodestar 35</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>407 ft</td></tr>
      <tr><td>Mistral 35</td><td>Barge</td><td>Tampa</td><td>1978</td><td>444 ft</td></tr>
      <tr><td>Nautilus 35</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>481 ft</td></tr>
      <tr><td>Osprey 35</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>518 ft</td></tr>
      <tr><td>Pelican 35</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>555 ft</td></tr>
      <tr><td>Quarterdeck 35</td><td>Tug</td><td>Galveston</td><td>1964</td><td>592 ft</td></tr>
      <tr><td>Riptide 35</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>629 ft</td></tr>
      <tr><td>Sextant 35</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>666 ft</td></tr>
      <tr><td>Tern 35</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>703 ft</td></tr>
      <tr><td>Albatross 36</td><td>Barge</td><td>Tampa</td><td>2016</td><td>740 ft</td></tr>
      <tr><td>Bluefin 36</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>777 ft</td></tr>
      <tr><td>Cormorant 36</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>814 ft</td></tr>
      <tr><td>Dauntless 36</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>851 ft</td></tr>
      <tr><td>Ember 36</td><td>Tug</td><td>Galveston</td><td>2002</td><td>888 ft</td></tr>
      <tr><td>Fathom 36</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>925 ft</td></tr>
      <tr><td>Gale 36</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>62 ft</td></tr>
      <tr><td>Halyard 36</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>99 ft</td></tr>
      <tr><td>Ironside 36</td><td>Barge</td><td>Tampa</td><td>1988</td><td>136 ft</td></tr>
      <tr><td>Juniper 36</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>173 ft</td></tr>
      <tr><td>Kestrel 36</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>210 ft</td></tr>
      <tr><td>Lodestar 36</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>247 ft</td></tr>
      <tr><td>Mistral 36</td><td>Tug</td><td>Galveston</td><td>1974</td><td>284 ft</td></tr>
      <tr><td>Nautilus 36</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>321 ft</td></tr>
      <tr><td>Osprey 36</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>358 ft</td></tr>
      <tr><td>Pelican 36</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>395 ft</td></tr>
      <tr><td>Quarterdeck 36</td><td>Barge</td><td>Tampa</td><td>1960</td><td>432 ft</td></tr>
      <tr><td>Riptide 36</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>469 ft</td></tr>
      <tr><td>Sextant 36</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>506 ft</td></tr>
      <tr><td>Tern 36</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>543 ft</td></tr>
      <tr><td>Albatross 37</td><td>Tug</td><td>Galveston</td><td>2012</td><td>580 ft</td></tr>
      <tr><td>Bluefin 37</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>617 ft</td></tr>
      <tr><td>Cormorant 37</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>654 ft</td></tr>
      <tr><td>Dauntless 37</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>691 ft</td></tr>
      <tr><td>Ember 37</td><td>Barge</td><td>Tampa</td><td>1998</td><td>728 ft</td></tr>
      <tr><td>Fathom 37</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>765 ft</td></tr>
      <tr><td>Gale 37</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>802 ft</td></tr>
      <tr><td>Halyard 37</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>839 ft</td></tr>
      <tr><td>Ironside 37</td><td>Tug</td><td>Galveston</td><td>1984</td><td>876 ft</td></tr>
      <tr><td>Juniper 37</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>913 ft</td></tr>
      <tr><td>Kestrel 37</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>50 ft</td></tr>
      <tr><td>Lodestar 37</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>87 ft</td></tr>
      <tr><td>Mistral 37</td><td>Barge</td><td>Tampa</td><td>1970</td><td>124 ft</td></tr>
      <tr><td>Nautilus 37</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>161 ft</td></tr>
      <tr><td>Osprey 37</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>198 ft</td></tr>
      <tr><td>Pelican 37</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>235 ft</td></tr>
      <tr><td>Quarterdeck 37</td><td>Tug</td><td>Galveston</td><td>2022</td><td>272 ft</td></tr>
      <tr><td>Riptide 37</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>309 ft</td></tr>
      <tr><td>Sextant 37</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>346 ft</td></tr>
      <tr><td>Tern 37</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>383 ft</td></tr>
      <tr><td>Albatross 38</td><td>Barge</td><td>Tampa</td><td>2008</td><td>420 ft</td></tr>
      <tr><td>Bluefin 38</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>457 ft</td></tr>
      <tr><td>Cormorant 38</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>494 ft</td></tr>
      <tr><td>Dauntless 38</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>531 ft</td></tr>
      <tr><td>Ember 38</td><td>Tug</td><td>Galveston</td><td>1994</td><td>568 ft</td></tr>
      <tr><td>Fathom 38</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>605 ft</td></tr>
      <tr><td>Gale 38</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>642 ft</td></tr>
      <tr><td>Halyard 38</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>679 ft</td></tr>
      <tr><td>Ironside 38</td><td>Barge</td><td>Tampa</td><td>1980</td><td>716 ft</td></tr>
      <tr><td>Juniper 38</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>753 ft</td></tr>
      <tr><td>Kestrel 38</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>790 ft</td></tr>
      <tr><td>Lodestar 38</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>827 ft</td></tr>
      <tr><td>Mistral 38</td><td>Tug</td><td>Galveston</td><td>1966</td><td>864 ft</td></tr>
      <tr><td>Nautilus 38</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>901 ft</td></tr>
      <tr><td>Osprey 38</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>938 ft</td></tr>
      <tr><td>Pelican 38</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>75 ft</td></tr>
      <tr><td>Quarterdeck 38</td><td>Barge</td><td>Tampa</td><td>2018</td><td>112 ft</td></tr>
      <tr><td>Riptide 38</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>149 ft</td></tr>
      <tr><td>Sextant 38</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>186 ft</td></tr>
      <tr><td>Tern 38</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>223 ft</td></tr>
      <tr><td>Albatross 39</td><td>Tug</td><td>Galveston</td><td>2004</td><td>260 ft</td></tr>
      <tr><td>Bluefin 39</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>297 ft</td></tr>
      <tr><td>Cormorant 39</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>334 ft</td></tr>
      <tr><td>Dauntless 39</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>371 ft</td></tr>
      <tr><td>Ember 39</td><td>Barge</td><td>Tampa</td><td>1990</td><td>408 ft</td></tr>
      <tr><td>Fathom 39</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>445 ft</td></tr>
      <tr><td>Gale 39</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>482 ft</td></tr>
      <tr><td>Halyard 39</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>519 ft</td></tr>
      <tr><td>Ironside 39</td><td>Tug</td><td>Galveston</td><td>1976</td><td>556 ft</td></tr>
      <tr><td>Juniper 39</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>593 ft</td></tr>
      <tr><td>Kestrel 39</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>630 ft</td></tr>
      <tr><td>Lodestar 39</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>667 ft</td></tr>
      <tr><td>Mistral 39</td><td>Barge</td><td>Tampa</td><td>1962</td><td>704 ft</td></tr>
      <tr><td>Nautilus 39</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>741 ft</td></tr>
      <tr><td>Osprey 39</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>778 ft</td></tr>
      <tr><td>Pelican 39</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>815 ft</td></tr>
      <tr><td>Quarterdeck 39</td><td>Tug</td><td>Galveston</td><td>2014</td><td>852 ft</td></tr>
      <tr><td>Riptide 39</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>889 ft</td></tr>
      <tr><td>Sextant 39</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>926 ft</td></tr>
      <tr><td>Tern 39</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>63 ft</td></tr>
      <tr><td>Albatross 40</td><td>Barge</td><td>Tampa</td><td>2000</td><td>100 ft</td></tr>
      <tr><td>Bluefin 40</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>137 ft</td></tr>
      <tr><td>Cormorant 40</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>174 ft</td></tr>
      <tr><td>Dauntless 40</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>211 ft</td></tr>
      <tr><td>Ember 40</td><td>Tug</td><td>Galveston</td><td>1986</td><td>248 ft</td></tr>
      <tr><td>Fathom 40</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>285 ft</td></tr>
      <tr><td>Gale 40</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>322 ft</td></tr>
      <tr><td>Halyard 40</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>359 ft</td></tr>
      <tr><td>Ironside 40</td><td>Barge</td><td>Tampa</td><td>1972</td><td>396 ft</td></tr>
      <tr><td>Juniper 40</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>433 ft</td></tr>
      <tr><td>Kestrel 40</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>470 ft</td></tr>
      <tr><td>Lodestar 40</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>507 ft</td></tr>
      <tr><td>Mistral 40</td><td>Tug</td><td>Galveston</td><td>1958</td><td>544 ft</td></tr>
      <tr><td>Nautilus 40</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>581 ft</td></tr>
      <tr><td>Osprey 40</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>618 ft</td></tr>
      <tr><td>Pelican 40</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>655 ft</td></tr>
      <tr><td>Quarterdeck 40</td><td>Barge</td><td>Tampa</td><td>2010</td><td>692 ft</td></tr>
      <tr><td>Riptide 40</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>729 ft</td></tr>
      <tr><td>Sextant 40</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>766 ft</td></tr>
      <tr><td>Tern 40</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>803 ft</td></tr>
      <tr><td>Albatross 41</td><td>Tug</td><td>Galveston</td><td>1996</td><td>840 ft</td></tr>
      <tr><td>Bluefin 41</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>877 ft</td></tr>
      <tr><td>Cormorant 41</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>914 ft</td></tr>
      <tr><td>Dauntless 41</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>51 ft</td></tr>
      <tr><td>Ember 41</td><td>Barge</td><td>Tampa</td><td>1982</td><td>88 ft</td></tr>
      <tr><td>Fathom 41</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>125 ft</td></tr>
      <tr><td>Gale 41</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>162 ft</td></tr>
      <tr><td>Halyard 41</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>199 ft</td></tr>
      <tr><td>Ironside 41</td><td>Tug</td><td>Galveston</td><td>1968</td><td>236 ft</td></tr>
      <tr><td>Juniper 41</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>273 ft</td></tr>
      <tr><td>Kestrel 41</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>310 ft</td></tr>
      <tr><td>Lodestar 41</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>347 ft</td></tr>
      <tr><td>Mistral 41</td><td>Barge</td><td>Tampa</td><td>2020</td><td>384 ft</td></tr>
      <tr><td>Nautilus 41</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>421 ft</td></tr>
      <tr><td>Osprey 41</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>458 ft</td></tr>
      <tr><td>Pelican 41</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>495 ft</td></tr>
      <tr><td>Quarterdeck 41</td><td>Tug</td><td>Galveston</td><td>2006</td><td>532 ft</td></tr>
      <tr><td>Riptide 41</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>569 ft</td></tr>
      <tr><td>Sextant 41</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>606 ft</td></tr>
      <tr><td>Tern 41</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>643 ft</td></tr>
      <tr><td>Albatross 42</td><td>Barge</td><td>Tampa</td><td>1992</td><td>680 ft</td></tr>
      <tr><td>Bluefin 42</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>717 ft</td></tr>
      <tr><td>Cormorant 42</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>754 ft</td></tr>
      <tr><td>Dauntless 42</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>791 ft</td></tr>
      <tr><td>Ember 42</td><td>Tug</td><td>Galveston</td><td>1978</td><td>828 ft</td></tr>
      <tr><td>Fathom 42</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>865 ft</td></tr>
      <tr><td>Gale 42</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>902 ft</td></tr>
      <tr><td>Halyard 42</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>939 ft</td></tr>
      <tr><td>Ironside 42</td><td>Barge</td><td>Tampa</td><td>1964</td><td>76 ft</td></tr>
      <tr><td>Juniper 42</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>113 ft</td></tr>
      <tr><td>Kestrel 42</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>150 ft</td></tr>
      <tr><td>Lodestar 42</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>187 ft</td></tr>
      <tr><td>Mistral 42</td><td>Tug</td><td>Galveston</td><td>2016</td><td>224 ft</td></tr>
      <tr><td>Nautilus 42</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>261 ft</td></tr>
      <tr><td>Osprey 42</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>298 ft</td></tr>
      <tr><td>Pelican 42</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>335 ft</td></tr>
      <tr><td>Quarterdeck 42</td><td>Barge</td><td>Tampa</td><td>2002</td><td>372 ft</td></tr>
      <tr><td>Riptide 42</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>409 ft</td></tr>
      <tr><td>Sextant 42</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>446 ft</td></tr>
      <tr><td>Tern 42</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>483 ft</td></tr>
      <tr><td>Albatross 43</td><td>Tug</td><td>Galveston</td><td>1988</td><td>520 ft</td></tr>
      <tr><td>Bluefin 43</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>557 ft</td></tr>
      <tr><td>Cormorant 43</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>594 ft</td></tr>
      <tr><td>Dauntless 43</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>631 ft</td></tr>
      <tr><td>Ember 43</td><td>Barge</td><td>Tampa</td><td>1974</td><td>668 ft</td></tr>
      <tr><td>Fathom 43</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>705 ft</td></tr>
      <tr><td>Gale 43</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>742 ft</td></tr>
      <tr><td>Halyard 43</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>779 ft</td></tr>
      <tr><td>Ironside 43</td><td>Tug</td><td>Galveston</td><td>1960</td><td>816 ft</td></tr>
      <tr><td>Juniper 43</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>853 ft</td></tr>
      <tr><td>Kestrel 43</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>890 ft</td></tr>
      <tr><td>Lodestar 43</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>927 ft</td></tr>
      <tr><td>Mistral 43</td><td>Barge</td><td>Tampa</td><td>2012</td><td>64 ft</td></tr>
      <tr><td>Nautilus 43</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>101 ft</td></tr>
      <tr><td>Osprey 43</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>138 ft</td></tr>
      <tr><td>Pelican 43</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>175 ft</td></tr>
      <tr><td>Quarterdeck 43</td><td>Tug</td><td>Galveston</td><td>1998</td><td>212 ft</td></tr>
      <tr><td>Riptide 43</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>249 ft</td></tr>
      <tr><td>Sextant 43</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>286 ft</td></tr>
      <tr><td>Tern 43</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>323 ft</td></tr>
      <tr><td>Albatross 44</td><td>Barge</td><td>Tampa</td><td>1984</td><td>360 ft</td></tr>
      <tr><td>Bluefin 44</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>397 ft</td></tr>
      <tr><td>Cormorant 44</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>434 ft</td></tr>
      <tr><td>Dauntless 44</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>471 ft</td></tr>
      <tr><td>Ember 44</td><td>Tug</td><td>Galveston</td><td>1970</td><td>508 ft</td></tr>
      <tr><td>Fathom 44</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>545 ft</td></tr>
      <tr><td>Gale 44</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>582 ft</td></tr>
      <tr><td>Halyard 44</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>619 ft</td></tr>
      <tr><td>Ironside 44</td><td>Barge</td><td>Tampa</td><td>2022</td><td>656 ft</td></tr>
      <tr><td>Juniper 44</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>693 ft</td></tr>
      <tr><td>Kestrel 44</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>730 ft</td></tr>
      <tr><td>Lodestar 44</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>767 ft</td></tr>
      <tr><td>Mistral 44</td><td>Tug</td><td>Galveston</td><td>2008</td><td>804 ft</td></tr>
      <tr><td>Nautilus 44</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>841 ft</td></tr>
      <tr><td>Osprey 44</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>878 ft</td></tr>
      <tr><td>Pelican 44</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>915 ft</td></tr>
      <tr><td>Quarterdeck 44</td><td>Barge</td><td>Tampa</td><td>1994</td><td>52 ft</td></tr>
      <tr><td>Riptide 44</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>89 ft</td></tr>
      <tr><td>Sextant 44</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>126 ft</td></tr>
      <tr><td>Tern 44</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>163 ft</td></tr>
      <tr><td>Albatross 45</td><td>Tug</td><td>Galveston</td><td>1980</td><td>200 ft</td></tr>
      <tr><td>Bluefin 45</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>237 ft</td></tr>
      <tr><td>Cormorant 45</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>274 ft</td></tr>
      <tr><td>Dauntless 45</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>311 ft</td></tr>
      <tr><td>Ember 45</td><td>Barge</td><td>Tampa</td><td>1966</td><td>348 ft</td></tr>
      <tr><td>Fathom 45</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>385 ft</td></tr>
      <tr><td>Gale 45</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>422 ft</td></tr>
      <tr><td>Halyard 45</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>459 ft</td></tr>
      <tr><td>Ironside 45</td><td>Tug</td><td>Galveston</td><td>2018</td><td>496 ft</td></tr>
      <tr><td>Juniper 45</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>533 ft</td></tr>
      <tr><td>Kestrel 45</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>570 ft</td></tr>
      <tr><td>Lodestar 45</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>607 ft</td></tr>
      <tr><td>Mistral 45</td><td>Barge</td><td>Tampa</td><td>2004</td><td>644 ft</td></tr>
      <tr><td>Nautilus 45</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>681 ft</td></tr>
      <tr><td>Osprey 45</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>718 ft</td></tr>
      <tr><td>Pelican 45</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>755 ft</td></tr>
      <tr><td>Quarterdeck 45</td><td>Tug</td><td>Galveston</td><td>1990</td><td>792 ft</td></tr>
      <tr><td>Riptide 45</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>829 ft</td></tr>
      <tr><td>Sextant 45</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>866 ft</td></tr>
      <tr><td>Tern 45</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>903 ft</td></tr>
      <tr><td>Albatross 46</td><td>Barge</td><td>Tampa</td><td>1976</td><td>40 ft</td></tr>
      <tr><td>Bluefin 46</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>77 ft</td></tr>
      <tr><td>Cormorant 46</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>114 ft</td></tr>
      <tr><td>Dauntless 46</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>151 ft</td></tr>
      <tr><td>Ember 46</td><td>Tug</td><td>Galveston</td><td>1962</td><td>188 ft</td></tr>
      <tr><td>Fathom 46</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>225 ft</td></tr>
      <tr><td>Gale 46</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>262 ft</td></tr>
      <tr><td>Halyard 46</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>299 ft</td></tr>
      <tr><td>Ironside 46</td><td>Barge</td><td>Tampa</td><td>2014</td><td>336 ft</td></tr>
      <tr><td>Juniper 46</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>373 ft</td></tr>
      <tr><td>Kestrel 46</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>410 ft</td></tr>
      <tr><td>Lodestar 46</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>447 ft</td></tr>
      <tr><td>Mistral 46</td><td>Tug</td><td>Galveston</td><td>2000</td><td>484 ft</td></tr>
      <tr><td>Nautilus 46</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>521 ft</td></tr>
      <tr><td>Osprey 46</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>558 ft</td></tr>
      <tr><td>Pelican 46</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>595 ft</td></tr>
      <tr><td>Quarterdeck 46</td><td>Barge</td><td>Tampa</td><td>1986</td><td>632 ft</td></tr>
      <tr><td>Riptide 46</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>669 ft</td></tr>
      <tr><td>Sextant 46</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>706 ft</td></tr>
      <tr><td>Tern 46</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>743 ft</td></tr>
      <tr><td>Albatross 47</td><td>Tug</td><td>Galveston</td><td>1972</td><td>780 ft</td></tr>
      <tr><td>Bluefin 47</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>817 ft</td></tr>
      <tr><td>Cormorant 47</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>854 ft</td></tr>
      <tr><td>Dauntless 47</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>891 ft</td></tr>
      <tr><td>Ember 47</td><td>Barge</td><td>Tampa</td><td>1958</td><td>928 ft</td></tr>
      <tr><td>Fathom 47</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>65 ft</td></tr>
      <tr><td>Gale 47</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>102 ft</td></tr>
      <tr><td>Halyard 47</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>139 ft</td></tr>
      <tr><td>Ironside 47</td><td>Tug</td><td>Galveston</td><td>2010</td><td>176 ft</td></tr>
      <tr><td>Juniper 47</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>213 ft</td></tr>
      <tr><td>Kestrel 47</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>250 ft</td></tr>
      <tr><td>Lodestar 47</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>287 ft</td></tr>
      <tr><td>Mistral 47</td><td>Barge</td><td>Tampa</td><td>1996</td><td>324 ft</td></tr>
      <tr><td>Nautilus 47</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>361 ft</td></tr>
      <tr><td>Osprey 47</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>398 ft</td></tr>
      <tr><td>Pelican 47</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>435 ft</td></tr>
      <tr><td>Quarterdeck 47</td><td>Tug</td><td>Galveston</td><td>1982</td><td>472 ft</td></tr>
      <tr><td>Riptide 47</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>509 ft</td></tr>
      <tr><td>Sextant 47</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>546 ft</td></tr>
      <tr><td>Tern 47</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>583 ft</td></tr>
      <tr><td>Albatross 48</td><td>Barge</td><td>Tampa</td><td>1968</td><td>620 ft</td></tr>
      <tr><td>Bluefin 48</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>657 ft</td></tr>
      <tr><td>Cormorant 48</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>694 ft</td></tr>
      <tr><td>Dauntless 48</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>731 ft</td></tr>
      <tr><td>Ember 48</td><td>Tug</td><td>Galveston</td><td>2020</td><td>768 ft</td></tr>
      <tr><td>Fathom 48</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>805 ft</td></tr>
      <tr><td>Gale 48</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>842 ft</td></tr>
      <tr><td>Halyard 48</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>879 ft</td></tr>
      <tr><td>Ironside 48</td><td>Barge</td><td>Tampa</td><td>2006</td><td>916 ft</td></tr>
      <tr><td>Juniper 48</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>53 ft</td></tr>
      <tr><td>Kestrel 48</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>90 ft</td></tr>
      <tr><td>Lodestar 48</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>127 ft</td></tr>
      <tr><td>Mistral 48</td><td>Tug</td><td>Galveston</td><td>1992</td><td>164 ft</td></tr>
      <tr><td>Nautilus 48</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>201 ft</td></tr>
      <tr><td>Osprey 48</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>238 ft</td></tr>
      <tr><td>Pelican 48</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>275 ft</td></tr>
      <tr><td>Quarterdeck 48</td><td>Barge</td><td>Tampa</td><td>1978</td><td>312 ft</td></tr>
      <tr><td>Riptide 48</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>349 ft</td></tr>
      <tr><td>Sextant 48</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>386 ft</td></tr>
      <tr><td>Tern 48</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>423 ft</td></tr>
      <tr><td>Albatross 49</td><td>Tug</td><td>Galveston</td><td>1964</td><td>460 ft</td></tr>
      <tr><td>Bluefin 49</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>497 ft</td></tr>
      <tr><td>Cormorant 49</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>534 ft</td></tr>
      <tr><td>Dauntless 49</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>571 ft</td></tr>
      <tr><td>Ember 49</td><td>Barge</td><td>Tampa</td><td>2016</td><td>608 ft</td></tr>
      <tr><td>Fathom 49</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>645 ft</td></tr>
      <tr><td>Gale 49</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>682 ft</td></tr>
      <tr><td>Halyard 49</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>719 ft</td></tr>
      <tr><td>Ironside 49</td><td>Tug</td><td>Galveston</td><td>2002</td><td>756 ft</td></tr>
      <tr><td>Juniper 49</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>793 ft</td></tr>
      <tr><td>Kestrel 49</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>830 ft</td></tr>
      <tr><td>Lodestar 49</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>867 ft</td></tr>
      <tr><td>Mistral 49</td><td>Barge</td><td>Tampa</td><td>1988</td><td>904 ft</td></tr>
      <tr><td>Nautilus 49</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>41 ft</td></tr>
      <tr><td>Osprey 49</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>78 ft</td></tr>
      <tr><td>Pelican 49</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>115 ft</td></tr>
      <tr><td>Quarterdeck 49</td><td>Tug</td><td>Galveston</td><td>1974</td><td>152 ft</td></tr>
      <tr><td>Riptide 49</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>189 ft</td></tr>
      <tr><td>Sextant 49</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>226 ft</td></tr>
      <tr><td>Tern 49</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>263 ft</td></tr>
      <tr><td>Albatross 50</td><td>Barge</td><td>Tampa</td><td>1960</td><td>300 ft</td></tr>
      <tr><td>Bluefin 50</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>337 ft</td></tr>
      <tr><td>Cormorant 50</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>374 ft</td></tr>
      <tr><td>Dauntless 50</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>411 ft</td></tr>
      <tr><td>Ember 50</td><td>Tug</td><td>Galveston</td><td>2012</td><td>448 ft</td></tr>
      <tr><td>Fathom 50</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>485 ft</td></tr>
      <tr><td>Gale 50</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>522 ft</td></tr>
      <tr><td>Halyard 50</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>559 ft</td></tr>
      <tr><td>Ironside 50</td><td>Barge</td><td>Tampa</td><td>1998</td><td>596 ft</td></tr>
      <tr><td>Juniper 50</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>633 ft</td></tr>
      <tr><td>Kestrel 50</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>670 ft</td></tr>
      <tr><td>Lodestar 50</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>707 ft</td></tr>
      <tr><td>Mistral 50</td><td>Tug</td><td>Galveston</td><td>1984</td><td>744 ft</td></tr>
      <tr><td>Nautilus 50</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>781 ft</td></tr>
      <tr><td>Osprey 50</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>818 ft</td></tr>
      <tr><td>Pelican 50</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>855 ft</td></tr>
      <tr><td>Quarterdeck 50</td><td>Barge</td><td>Tampa</td><td>1970</td><td>892 ft</td></tr>
      <tr><td>Riptide 50</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>929 ft</td></tr>
      <tr><td>Sextant 50</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>66 ft</td></tr>
      <tr><td>Tern 50</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>103 ft</td></tr>
      <tr><td>Albatross 51</td><td>Tug</td><td>Galveston</td><td>2022</td><td>140 ft</td></tr>
      <tr><td>Bluefin 51</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>177 ft</td></tr>
      <tr><td>Cormorant 51</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>214 ft</td></tr>
      <tr><td>Dauntless 51</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>251 ft</td></tr>
      <tr><td>Ember 51</td><td>Barge</td><td>Tampa</td><td>2008</td><td>288 ft</td></tr>
      <tr><td>Fathom 51</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>325 ft</td></tr>
      <tr><td>Gale 51</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>362 ft</td></tr>
      <tr><td>Halyard 51</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>399 ft</td></tr>
      <tr><td>Ironside 51</td><td>Tug</td><td>Galveston</td><td>1994</td><td>436 ft</td></tr>
      <tr><td>Juniper 51</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>473 ft</td></tr>
      <tr><td>Kestrel 51</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>510 ft</td></tr>
      <tr><td>Lodestar 51</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>547 ft</td></tr>
      <tr><td>Mistral 51</td><td>Barge</td><td>Tampa</td><td>1980</td><td>584 ft</td></tr>
      <tr><td>Nautilus 51</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>621 ft</td></tr>
      <tr><td>Osprey 51</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>658 ft</td></tr>
      <tr><td>Pelican 51</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>695 ft</td></tr>
      <tr><td>Quarterdeck 51</td><td>Tug</td><td>Galveston</td><td>1966</td><td>732 ft</td></tr>
      <tr><td>Riptide 51</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>769 ft</td></tr>
      <tr><td>Sextant 51</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>806 ft</td></tr>
      <tr><td>Tern 51</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>843 ft</td></tr>
      <tr><td>Albatross 52</td><td>Barge</td><td>Tampa</td><td>2018</td><td>880 ft</td></tr>
      <tr><td>Bluefin 52</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>917 ft</td></tr>
      <tr><td>Cormorant 52</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>54 ft</td></tr>
      <tr><td>Dauntless 52</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>91 ft</td></tr>
      <tr><td>Ember 52</td><td>Tug</td><td>Galveston</td><td>2004</td><td>128 ft</td></tr>
      <tr><td>Fathom 52</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>165 ft</td></tr>
      <tr><td>Gale 52</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>202 ft</td></tr>
      <tr><td>Halyard 52</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>239 ft</td></tr>
      <tr><td>Ironside 52</td><td>Barge</td><td>Tampa</td><td>1990</td><td>276 ft</td></tr>
      <tr><td>Juniper 52</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>313 ft</td></tr>
      <tr><td>Kestrel 52</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>350 ft</td></tr>
      <tr><td>Lodestar 52</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>387 ft</td></tr>
      <tr><td>Mistral 52</td><td>Tug</td><td>Galveston</td><td>1976</td><td>424 ft</td></tr>
      <tr><td>Nautilus 52</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>461 ft</td></tr>
      <tr><td>Osprey 52</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>498 ft</td></tr>
      <tr><td>Pelican 52</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>535 ft</td></tr>
      <tr><td>Quarterdeck 52</td><td>Barge</td><td>Tampa</td><td>1962</td><td>572 ft</td></tr>
      <tr><td>Riptide 52</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>609 ft</td></tr>
      <tr><td>Sextant 52</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>646 ft</td></tr>
      <tr><td>Tern 52</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>683 ft</td></tr>
      <tr><td>Albatross 53</td><td>Tug</td><td>Galveston</td><td>2014</td><td>720 ft</td></tr>
      <tr><td>Bluefin 53</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>757 ft</td></tr>
      <tr><td>Cormorant 53</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>794 ft</td></tr>
      <tr><td>Dauntless 53</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>831 ft</td></tr>
      <tr><td>Ember 53</td><td>Barge</td><td>Tampa</td><td>2000</td><td>868 ft</td></tr>
      <tr><td>Fathom 53</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>905 ft</td></tr>
      <tr><td>Gale 53</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>42 ft</td></tr>
      <tr><td>Halyard 53</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>79 ft</td></tr>
      <tr><td>Ironside 53</td><td>Tug</td><td>Galveston</td><td>1986</td><td>116 ft</td></tr>
      <tr><td>Juniper 53</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>153 ft</td></tr>
      <tr><td>Kestrel 53</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>190 ft</td></tr>
      <tr><td>Lodestar 53</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>227 ft</td></tr>
      <tr><td>Mistral 53</td><td>Barge</td><td>Tampa</td><td>1972</td><td>264 ft</td></tr>
      <tr><td>Nautilus 53</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>301 ft</td></tr>
      <tr><td>Osprey 53</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>338 ft</td></tr>
      <tr><td>Pelican 53</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>375 ft</td></tr>
      <tr><td>Quarterdeck 53</td><td>Tug</td><td>Galveston</td><td>1958</td><td>412 ft</td></tr>
      <tr><td>Riptide 53</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>449 ft</td></tr>
      <tr><td>Sextant 53</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>486 ft</td></tr>
      <tr><td>Tern 53</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>523 ft</td></tr>
      <tr><td>Albatross 54</td><td>Barge</td><td>Tampa</td><td>2010</td><td>560 ft</td></tr>
      <tr><td>Bluefin 54</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>597 ft</td></tr>
      <tr><td>Cormorant 54</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>634 ft</td></tr>
      <tr><td>Dauntless 54</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>671 ft</td></tr>
      <tr><td>Ember 54</td><td>Tug</td><td>Galveston</td><td>1996</td><td>708 ft</td></tr>
      <tr><td>Fathom 54</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>745 ft</td></tr>
      <tr><td>Gale 54</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>782 ft</td></tr>
      <tr><td>Halyard 54</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>819 ft</td></tr>
      <tr><td>Ironside 54</td><td>Barge</td><td>Tampa</td><td>1982</td><td>856 ft</td></tr>
      <tr><td>Juniper 54</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>893 ft</td></tr>
      <tr><td>Kestrel 54</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>930 ft</td></tr>
      <tr><td>Lodestar 54</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>67 ft</td></tr>
      <tr><td>Mistral 54</td><td>Tug</td><td>Galveston</td><td>1968</td><td>104 ft</td></tr>
      <tr><td>Nautilus 54</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>141 ft</td></tr>
      <tr><td>Osprey 54</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>178 ft</td></tr>
      <tr><td>Pelican 54</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>215 ft</td></tr>
      <tr><td>Quarterdeck 54</td><td>Barge</td><td>Tampa</td><td>2020</td><td>252 ft</td></tr>
      <tr><td>Riptide 54</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>289 ft</td></tr>
      <tr><td>Sextant 54</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>326 ft</td></tr>
      <tr><td>Tern 54</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>363 ft</td></tr>
      <tr><td>Albatross 55</td><td>Tug</td><td>Galveston</td><td>2006</td><td>400 ft</td></tr>
      <tr><td>Bluefin 55</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>437 ft</td></tr>
      <tr><td>Cormorant 55</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>474 ft</td></tr>
      <tr><td>Dauntless 55</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>511 ft</td></tr>
      <tr><td>Ember 55</td><td>Barge</td><td>Tampa</td><td>1992</td><td>548 ft</td></tr>
      <tr><td>Fathom 55</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>585 ft</td></tr>
      <tr><td>Gale 55</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>622 ft</td></tr>
      <tr><td>Halyard 55</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>659 ft</td></tr>
      <tr><td>Ironside 55</td><td>Tug</td><td>Galveston</td><td>1978</td><td>696 ft</td></tr>
      <tr><td>Juniper 55</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>733 ft</td></tr>
      <tr><td>Kestrel 55</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>770 ft</td></tr>
      <tr><td>Lodestar 55</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>807 ft</td></tr>
      <tr><td>Mistral 55</td><td>Barge</td><td>Tampa</td><td>1964</td><td>844 ft</td></tr>
      <tr><td>Nautilus 55</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>881 ft</td></tr>
      <tr><td>Osprey 55</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>918 ft</td></tr>
      <tr><td>Pelican 55</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>55 ft</td></tr>
      <tr><td>Quarterdeck 55</td><td>Tug</td><td>Galveston</td><td>2016</td><td>92 ft</td></tr>
      <tr><td>Riptide 55</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>129 ft</td></tr>
      <tr><td>Sextant 55</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>166 ft</td></tr>
      <tr><td>Tern 55</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>203 ft</td></tr>
      <tr><td>Albatross 56</td><td>Barge</td><td>Tampa</td><td>2002</td><td>240 ft</td></tr>
      <tr><td>Bluefin 56</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>277 ft</td></tr>
      <tr><td>Cormorant 56</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>314 ft</td></tr>
      <tr><td>Dauntless 56</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>351 ft</td></tr>
      <tr><td>Ember 56</td><td>Tug</td><td>Galveston</td><td>1988</td><td>388 ft</td></tr>
      <tr><td>Fathom 56</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>425 ft</td></tr>
      <tr><td>Gale 56</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>462 ft</td></tr>
      <tr><td>Halyard 56</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>499 ft</td></tr>
      <tr><td>Ironside 56</td><td>Barge</td><td>Tampa</td><td>1974</td><td>536 ft</td></tr>
      <tr><td>Juniper 56</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>573 ft</td></tr>
      <tr><td>Kestrel 56</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>610 ft</td></tr>
      <tr><td>Lodestar 56</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>647 ft</td></tr>
      <tr><td>Mistral 56</td><td>Tug</td><td>Galveston</td><td>1960</td><td>684 ft</td></tr>
      <tr><td>Nautilus 56</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>721 ft</td></tr>
      <tr><td>Osprey 56</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>758 ft</td></tr>
      <tr><td>Pelican 56</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>795 ft</td></tr>
      <tr><td>Quarterdeck 56</td><td>Barge</td><td>Tampa</td><td>2012</td><td>832 ft</td></tr>
      <tr><td>Riptide 56</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>869 ft</td></tr>
      <tr><td>Sextant 56</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>906 ft</td></tr>
      <tr><td>Tern 56</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>43 ft</td></tr>
      <tr><td>Albatross 57</td><td>Tug</td><td>Galveston</td><td>1998</td><td>80 ft</td></tr>
      <tr><td>Bluefin 57</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>117 ft</td></tr>
      <tr><td>Cormorant 57</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>154 ft</td></tr>
      <tr><td>Dauntless 57</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>191 ft</td></tr>
      <tr><td>Ember 57</td><td>Barge</td><td>Tampa</td><td>1984</td><td>228 ft</td></tr>
      <tr><td>Fathom 57</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>265 ft</td></tr>
      <tr><td>Gale 57</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>302 ft</td></tr>
      <tr><td>Halyard 57</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>339 ft</td></tr>
      <tr><td>Ironside 57</td><td>Tug</td><td>Galveston</td><td>1970</td><td>376 ft</td></tr>
      <tr><td>Juniper 57</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>413 ft</td></tr>
      <tr><td>Kestrel 57</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>450 ft</td></tr>
      <tr><td>Lodestar 57</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>487 ft</td></tr>
      <tr><td>Mistral 57</td><td>Barge</td><td>Tampa</td><td>2022</td><td>524 ft</td></tr>
      <tr><td>Nautilus 57</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>561 ft</td></tr>
      <tr><td>Osprey 57</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>598 ft</td></tr>
      <tr><td>Pelican 57</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>635 ft</td></tr>
      <tr><td>Quarterdeck 57</td><td>Tug</td><td>Galveston</td><td>2008</td><td>672 ft</td></tr>
      <tr><td>Riptide 57</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>709 ft</td></tr>
      <tr><td>Sextant 57</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>746 ft</td></tr>
      <tr><td>Tern 57</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>783 ft</td></tr>
      <tr><td>Albatross 58</td><td>Barge</td><td>Tampa</td><td>1994</td><td>820 ft</td></tr>
      <tr><td>Bluefin 58</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>857 ft</td></tr>
      <tr><td>Cormorant 58</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>894 ft</td></tr>
      <tr><td>Dauntless 58</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>931 ft</td></tr>
      <tr><td>Ember 58</td><td>Tug</td><td>Galveston</td><td>1980</td><td>68 ft</td></tr>
      <tr><td>Fathom 58</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>105 ft</td></tr>
      <tr><td>Gale 58</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>142 ft</td></tr>
      <tr><td>Halyard 58</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>179 ft</td></tr>
      <tr><td>Ironside 58</td><td>Barge</td><td>Tampa</td><td>1966</td><td>216 ft</td></tr>
      <tr><td>Juniper 58</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>253 ft</td></tr>
      <tr><td>Kestrel 58</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>290 ft</td></tr>
      <tr><td>Lodestar 58</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>327 ft</td></tr>
      <tr><td>Mistral 58</td><td>Tug</td><td>Galveston</td><td>2018</td><td>364 ft</td></tr>
      <tr><td>Nautilus 58</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>401 ft</td></tr>
      <tr><td>Osprey 58</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>438 ft</td></tr>
      <tr><td>Pelican 58</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>475 ft</td></tr>
      <tr><td>Quarterdeck 58</td><td>Barge</td><td>Tampa</td><td>2004</td><td>512 ft</td></tr>
      <tr><td>Riptide 58</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>549 ft</td></tr>
      <tr><td>Sextant 58</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>586 ft</td></tr>
      <tr><td>Tern 58</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>623 ft</td></tr>
      <tr><td>Albatross 59</td><td>Tug</td><td>Galveston</td><td>1990</td><td>660 ft</td></tr>
      <tr><td>Bluefin 59</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>697 ft</td></tr>
      <tr><td>Cormorant 59</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>734 ft</td></tr>
      <tr><td>Dauntless 59</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>771 ft</td></tr>
      <tr><td>Ember 59</td><td>Barge</td><td>Tampa</td><td>1976</td><td>808 ft</td></tr>
      <tr><td>Fathom 59</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>845 ft</td></tr>
      <tr><td>Gale 59</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>882 ft</td></tr>
      <tr><td>Halyard 59</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>919 ft</td></tr>
      <tr><td>Ironside 59</td><td>Tug</td><td>Galveston</td><td>1962</td><td>56 ft</td></tr>
      <tr><td>Juniper 59</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>93 ft</td></tr>
      <tr><td>Kestrel 59</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>130 ft</td></tr>
      <tr><td>Lodestar 59</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>167 ft</td></tr>
      <tr><td>Mistral 59</td><td>Barge</td><td>Tampa</td><td>2014</td><td>204 ft</td></tr>
      <tr><td>Nautilus 59</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>241 ft</td></tr>
      <tr><td>Osprey 59</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>278 ft</td></tr>
      <tr><td>Pelican 59</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>315 ft</td></tr>
      <tr><td>Quarterdeck 59</td><td>Tug</td><td>Galveston</td><td>2000</td><td>352 ft</td></tr>
      <tr><td>Riptide 59</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>389 ft</td></tr>
      <tr><td>Sextant 59</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>426 ft</td></tr>
      <tr><td>Tern 59</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>463 ft</td></tr>
      <tr><td>Albatross 60</td><td>Barge</td><td>Tampa</td><td>1986</td><td>500 ft</td></tr>
      <tr><td>Bluefin 60</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>537 ft</td></tr>
      <tr><td>Cormorant 60</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>574 ft</td></tr>
      <tr><td>Dauntless 60</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>611 ft</td></tr>
      <tr><td>Ember 60</td><td>Tug</td><td>Galveston</td><td>1972</td><td>648 ft</td></tr>
      <tr><td>Fathom 60</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>685 ft</td></tr>
      <tr><td>Gale 60</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>722 ft</td></tr>
      <tr><td>Halyard 60</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>759 ft</td></tr>
      <tr><td>Ironside 60</td><td>Barge</td><td>Tampa</td><td>1958</td><td>796 ft</td></tr>
      <tr><td>Juniper 60</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>833 ft</td></tr>
      <tr><td>Kestrel 60</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>870 ft</td></tr>
      <tr><td>Lodestar 60</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>907 ft</td></tr>
      <tr><td>Mistral 60</td><td>Tug</td><td>Galveston</td><td>2010</td><td>44 ft</td></tr>
      <tr><td>Nautilus 60</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>81 ft</td></tr>
      <tr><td>Osprey 60</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>118 ft</td></tr>
      <tr><td>Pelican 60</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>155 ft</td></tr>
      <tr><td>Quarterdeck 60</td><td>Barge</td><td>Tampa</td><td>1996</td><td>192 ft</td></tr>
      <tr><td>Riptide 60</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>229 ft</td></tr>
      <tr><td>Sextant 60</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>266 ft</td></tr>
      <tr><td>Tern 60</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>303 ft</td></tr>
      <tr><td>Albatross 61</td><td>Tug</td><td>Galveston</td><td>1982</td><td>340 ft</td></tr>
      <tr><td>Bluefin 61</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>377 ft</td></tr>
      <tr><td>Cormorant 61</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>414 ft</td></tr>
      <tr><td>Dauntless 61</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>451 ft</td></tr>
      <tr><td>Ember 61</td><td>Barge</td><td>Tampa</td><td>1968</td><td>488 ft</td></tr>
      <tr><td>Fathom 61</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>525 ft</td></tr>
      <tr><td>Gale 61</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>562 ft</td></tr>
      <tr><td>Halyard 61</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>599 ft</td></tr>
      <tr><td>Ironside 61</td><td>Tug</td><td>Galveston</td><td>2020</td><td>636 ft</td></tr>
      <tr><td>Juniper 61</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>673 ft</td></tr>
      <tr><td>Kestrel 61</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>710 ft</td></tr>
      <tr><td>Lodestar 61</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>747 ft</td></tr>
      <tr><td>Mistral 61</td><td>Barge</td><td>Tampa</td><td>2006</td><td>784 ft</td></tr>
      <tr><td>Nautilus 61</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>821 ft</td></tr>
      <tr><td>Osprey 61</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>858 ft</td></tr>
      <tr><td>Pelican 61</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>895 ft</td></tr>
      <tr><td>Quarterdeck 61</td><td>Tug</td><td>Galveston</td><td>1992</td><td>932 ft</td></tr>
      <tr><td>Riptide 61</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>69 ft</td></tr>
      <tr><td>Sextant 61</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>106 ft</td></tr>
      <tr><td>Tern 61</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>143 ft</td></tr>
      <tr><td>Albatross 62</td><td>Barge</td><td>Tampa</td><td>1978</td><td>180 ft</td></tr>
      <tr><td>Bluefin 62</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>217 ft</td></tr>
      <tr><td>Cormorant 62</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>254 ft</td></tr>
      <tr><td>Dauntless 62</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>291 ft</td></tr>
      <tr><td>Ember 62</td><td>Tug</td><td>Galveston</td><td>1964</td><td>328 ft</td></tr>
      <tr><td>Fathom 62</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>365 ft</td></tr>
      <tr><td>Gale 62</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>402 ft</td></tr>
      <tr><td>Halyard 62</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>439 ft</td></tr>
      <tr><td>Ironside 62</td><td>Barge</td><td>Tampa</td><td>2016</td><td>476 ft</td></tr>
      <tr><td>Juniper 62</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>513 ft</td></tr>
      <tr><td>Kestrel 62</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>550 ft</td></tr>
      <tr><td>Lodestar 62</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>587 ft</td></tr>
      <tr><td>Mistral 62</td><td>Tug</td><td>Galveston</td><td>2002</td><td>624 ft</td></tr>
      <tr><td>Nautilus 62</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>661 ft</td></tr>
      <tr><td>Osprey 62</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>698 ft</td></tr>
      <tr><td>Pelican 62</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>735 ft</td></tr>
      <tr><td>Quarterdeck 62</td><td>Barge</td><td>Tampa</td><td>1988</td><td>772 ft</td></tr>
      <tr><td>Riptide 62</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>809 ft</td></tr>
      <tr><td>Sextant 62</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>846 ft</td></tr>
      <tr><td>Tern 62</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>883 ft</td></tr>
      <tr><td>Albatross 63</td><td>Tug</td><td>Galveston</td><td>1974</td><td>920 ft</td></tr>
      <tr><td>Bluefin 63</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>57 ft</td></tr>
      <tr><td>Cormorant 63</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>94 ft</td></tr>
      <tr><td>Dauntless 63</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>131 ft</td></tr>
      <tr><td>Ember 63</td><td>Barge</td><td>Tampa</td><td>1960</td><td>168 ft</td></tr>
      <tr><td>Fathom 63</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>205 ft</td></tr>
      <tr><td>Gale 63</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>242 ft</td></tr>
      <tr><td>Halyard 63</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>279 ft</td></tr>
      <tr><td>Ironside 63</td><td>Tug</td><td>Galveston</td><td>2012</td><td>316 ft</td></tr>
      <tr><td>Juniper 63</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>353 ft</td></tr>
      <tr><td>Kestrel 63</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>390 ft</td></tr>
      <tr><td>Lodestar 63</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>427 ft</td></tr>
      <tr><td>Mistral 63</td><td>Barge</td><td>Tampa</td><td>1998</td><td>464 ft</td></tr>
      <tr><td>Nautilus 63</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>501 ft</td></tr>
      <tr><td>Osprey 63</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>538 ft</td></tr>
      <tr><td>Pelican 63</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>575 ft</td></tr>
      <tr><td>Quarterdeck 63</td><td>Tug</td><td>Galveston</td><td>1984</td><td>612 ft</td></tr>
      <tr><td>Riptide 63</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>649 ft</td></tr>
      <tr><td>Sextant 63</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>686 ft</td></tr>
      <tr><td>Tern 63</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>723 ft</td></tr>
      <tr><td>Albatross 64</td><td>Barge</td><td>Tampa</td><td>1970</td><td>760 ft</td></tr>
      <tr><td>Bluefin 64</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>797 ft</td></tr>
      <tr><td>Cormorant 64</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>834 ft</td></tr>
      <tr><td>Dauntless 64</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>871 ft</td></tr>
      <tr><td>Ember 64</td><td>Tug</td><td>Galveston</td><td>2022</td><td>908 ft</td></tr>
      <tr><td>Fathom 64</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>45 ft</td></tr>
      <tr><td>Gale 64</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>82 ft</td></tr>
      <tr><td>Halyard 64</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>119 ft</td></tr>
      <tr><td>Ironside 64</td><td>Barge</td><td>Tampa</td><td>2008</td><td>156 ft</td></tr>
      <tr><td>Juniper 64</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>193 ft</td></tr>
      <tr><td>Kestrel 64</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>230 ft</td></tr>
      <tr><td>Lodestar 64</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>267 ft</td></tr>
      <tr><td>Mistral 64</td><td>Tug</td><td>Galveston</td><td>1994</td><td>304 ft</td></tr>
      <tr><td>Nautilus 64</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>341 ft</td></tr>
      <tr><td>Osprey 64</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>378 ft</td></tr>
      <tr><td>Pelican 64</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>415 ft</td></tr>
      <tr><td>Quarterdeck 64</td><td>Barge</td><td>Tampa</td><td>1980</td><td>452 ft</td></tr>
      <tr><td>Riptide 64</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>489 ft</td></tr>
      <tr><td>Sextant 64</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>526 ft</td></tr>
      <tr><td>Tern 64</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>563 ft</td></tr>
      <tr><td>Albatross 65</td><td>Tug</td><td>Galveston</td><td>1966</td><td>600 ft</td></tr>
      <tr><td>Bluefin 65</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>637 ft</td></tr>
      <tr><td>Cormorant 65</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>674 ft</td></tr>
      <tr><td>Dauntless 65</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>711 ft</td></tr>
      <tr><td>Ember 65</td><td>Barge</td><td>Tampa</td><td>2018</td><td>748 ft</td></tr>
      <tr><td>Fathom 65</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>785 ft</td></tr>
      <tr><td>Gale 65</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>822 ft</td></tr>
      <tr><td>Halyard 65</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>859 ft</td></tr>
      <tr><td>Ironside 65</td><td>Tug</td><td>Galveston</td><td>2004</td><td>896 ft</td></tr>
      <tr><td>Juniper 65</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>933 ft</td></tr>
      <tr><td>Kestrel 65</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>70 ft</td></tr>
      <tr><td>Lodestar 65</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>107 ft</td></tr>
      <tr><td>Mistral 65</td><td>Barge</td><td>Tampa</td><td>1990</td><td>144 ft</td></tr>
      <tr><td>Nautilus 65</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>181 ft</td></tr>
      <tr><td>Osprey 65</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>218 ft</td></tr>
      <tr><td>Pelican 65</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>255 ft</td></tr>
      <tr><td>Quarterdeck 65</td><td>Tug</td><td>Galveston</td><td>1976</td><td>292 ft</td></tr>
      <tr><td>Riptide 65</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>329 ft</td></tr>
      <tr><td>Sextant 65</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>366 ft</td></tr>
      <tr><td>Tern 65</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>403 ft</td></tr>
      <tr><td>Albatross 66</td><td>Barge</td><td>Tampa</td><td>1962</td><td>440 ft</td></tr>
      <tr><td>Bluefin 66</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>477 ft</td></tr>
      <tr><td>Cormorant 66</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>514 ft</td></tr>
      <tr><td>Dauntless 66</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>551 ft</td></tr>
      <tr><td>Ember 66</td><td>Tug</td><td>Galveston</td><td>2014</td><td>588 ft</td></tr>
      <tr><td>Fathom 66</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>625 ft</td></tr>
      <tr><td>Gale 66</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>662 ft</td></tr>
      <tr><td>Halyard 66</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>699 ft</td></tr>
      <tr><td>Ironside 66</td><td>Barge</td><td>Tampa</td><td>2000</td><td>736 ft</td></tr>
      <tr><td>Juniper 66</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>773 ft</td></tr>
      <tr><td>Kestrel 66</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>810 ft</td></tr>
      <tr><td>Lodestar 66</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>847 ft</td></tr>
      <tr><td>Mistral 66</td><td>Tug</td><td>Galveston</td><td>1986</td><td>884 ft</td></tr>
      <tr><td>Nautilus 66</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>921 ft</td></tr>
      <tr><td>Osprey 66</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>58 ft</td></tr>
      <tr><td>Pelican 66</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>95 ft</td></tr>
      <tr><td>Quarterdeck 66</td><td>Barge</td><td>Tampa</td><td>1972</td><td>132 ft</td></tr>
      <tr><td>Riptide 66</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>169 ft</td></tr>
      <tr><td>Sextant 66</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>206 ft</td></tr>
      <tr><td>Tern 66</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>243 ft</td></tr>
      <tr><td>Albatross 67</td><td>Tug</td><td>Galveston</td><td>1958</td><td>280 ft</td></tr>
      <tr><td>Bluefin 67</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>317 ft</td></tr>
      <tr><td>Cormorant 67</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>354 ft</td></tr>
      <tr><td>Dauntless 67</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>391 ft</td></tr>
      <tr><td>Ember 67</td><td>Barge</td><td>Tampa</td><td>2010</td><td>428 ft</td></tr>
      <tr><td>Fathom 67</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>465 ft</td></tr>
      <tr><td>Gale 67</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>502 ft</td></tr>
      <tr><td>Halyard 67</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>539 ft</td></tr>
      <tr><td>Ironside 67</td><td>Tug</td><td>Galveston</td><td>1996</td><td>576 ft</td></tr>
      <tr><td>Juniper 67</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>613 ft</td></tr>
      <tr><td>Kestrel 67</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>650 ft</td></tr>
      <tr><td>Lodestar 67</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>687 ft</td></tr>
      <tr><td>Mistral 67</td><td>Barge</td><td>Tampa</td><td>1982</td><td>724 ft</td></tr>
      <tr><td>Nautilus 67</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>761 ft</td></tr>
      <tr><td>Osprey 67</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>798 ft</td></tr>
      <tr><td>Pelican 67</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>835 ft</td></tr>
      <tr><td>Quarterdeck 67</td><td>Tug</td><td>Galveston</td><td>1968</td><td>872 ft</td></tr>
      <tr><td>Riptide 67</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>909 ft</td></tr>
      <tr><td>Sextant 67</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>46 ft</td></tr>
      <tr><td>Tern 67</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>83 ft</td></tr>
      <tr><td>Albatross 68</td><td>Barge</td><td>Tampa</td><td>2020</td><td>120 ft</td></tr>
      <tr><td>Bluefin 68</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>157 ft</td></tr>
      <tr><td>Cormorant 68</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>194 ft</td></tr>
      <tr><td>Dauntless 68</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>231 ft</td></tr>
      <tr><td>Ember 68</td><td>Tug</td><td>Galveston</td><td>2006</td><td>268 ft</td></tr>
      <tr><td>Fathom 68</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>305 ft</td></tr>
      <tr><td>Gale 68</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>342 ft</td></tr>
      <tr><td>Halyard 68</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>379 ft</td></tr>
      <tr><td>Ironside 68</td><td>Barge</td><td>Tampa</td><td>1992</td><td>416 ft</td></tr>
      <tr><td>Juniper 68</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>453 ft</td></tr>
      <tr><td>Kestrel 68</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>490 ft</td></tr>
      <tr><td>Lodestar 68</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>527 ft</td></tr>
      <tr><td>Mistral 68</td><td>Tug</td><td>Galveston</td><td>1978</td><td>564 ft</td></tr>
      <tr><td>Nautilus 68</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>601 ft</td></tr>
      <tr><td>Osprey 68</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>638 ft</td></tr>
      <tr><td>Pelican 68</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>675 ft</td></tr>
      <tr><td>Quarterdeck 68</td><td>Barge</td><td>Tampa</td><td>1964</td><td>712 ft</td></tr>
      <tr><td>Riptide 68</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>749 ft</td></tr>
      <tr><td>Sextant 68</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>786 ft</td></tr>
      <tr><td>Tern 68</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>823 ft</td></tr>
      <tr><td>Albatross 69</td><td>Tug</td><td>Galveston</td><td>2016</td><td>860 ft</td></tr>
      <tr><td>Bluefin 69</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>897 ft</td></tr>
      <tr><td>Cormorant 69</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>934 ft</td></tr>
      <tr><td>Dauntless 69</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>71 ft</td></tr>
      <tr><td>Ember 69</td><td>Barge</td><td>Tampa</td><td>2002</td><td>108 ft</td></tr>
      <tr><td>Fathom 69</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>145 ft</td></tr>
      <tr><td>Gale 69</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>182 ft</td></tr>
      <tr><td>Halyard 69</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>219 ft</td></tr>
      <tr><td>Ironside 69</td><td>Tug</td><td>Galveston</td><td>1988</td><td>256 ft</td></tr>
      <tr><td>Juniper 69</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>293 ft</td></tr>
      <tr><td>Kestrel 69</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>330 ft</td></tr>
      <tr><td>Lodestar 69</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>367 ft</td></tr>
      <tr><td>Mistral 69</td><td>Barge</td><td>Tampa</td><td>1974</td><td>404 ft</td></tr>
      <tr><td>Nautilus 69</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>441 ft</td></tr>
      <tr><td>Osprey 69</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>478 ft</td></tr>
      <tr><td>Pelican 69</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>515 ft</td></tr>
      <tr><td>Quarterdeck 69</td><td>Tug</td><td>Galveston</td><td>1960</td><td>552 ft</td></tr>
      <tr><td>Riptide 69</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>589 ft</td></tr>
      <tr><td>Sextant 69</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>626 ft</td></tr>
      <tr><td>Tern 69</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>663 ft</td></tr>
      <tr><td>Albatross 70</td><td>Barge</td><td>Tampa</td><td>2012</td><td>700 ft</td></tr>
      <tr><td>Bluefin 70</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>737 ft</td></tr>
      <tr><td>Cormorant 70</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>774 ft</td></tr>
      <tr><td>Dauntless 70</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>811 ft</td></tr>
      <tr><td>Ember 70</td><td>Tug</td><td>Galveston</td><td>1998</td><td>848 ft</td></tr>
      <tr><td>Fathom 70</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>885 ft</td></tr>
      <tr><td>Gale 70</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>922 ft</td></tr>
      <tr><td>Halyard 70</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>59 ft</td></tr>
      <tr><td>Ironside 70</td><td>Barge</td><td>Tampa</td><td>1984</td><td>96 ft</td></tr>
      <tr><td>Juniper 70</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>133 ft</td></tr>
      <tr><td>Kestrel 70</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>170 ft</td></tr>
      <tr><td>Lodestar 70</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>207 ft</td></tr>
      <tr><td>Mistral 70</td><td>Tug</td><td>Galveston</td><td>1970</td><td>244 ft</td></tr>
      <tr><td>Nautilus 70</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>281 ft</td></tr>
      <tr><td>Osprey 70</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>318 ft</td></tr>
      <tr><td>Pelican 70</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>355 ft</td></tr>
      <tr><td>Quarterdeck 70</td><td>Barge</td><td>Tampa</td><td>2022</td><td>392 ft</td></tr>
      <tr><td>Riptide 70</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>429 ft</td></tr>
      <tr><td>Sextant 70</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>466 ft</td></tr>
      <tr><td>Tern 70</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>503 ft</td></tr>
      <tr><td>Albatross 71</td><td>Tug</td><td>Galveston</td><td>2008</td><td>540 ft</td></tr>
      <tr><td>Bluefin 71</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>577 ft</td></tr>
      <tr><td>Cormorant 71</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>614 ft</td></tr>
      <tr><td>Dauntless 71</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>651 ft</td></tr>
      <tr><td>Ember 71</td><td>Barge</td><td>Tampa</td><td>1994</td><td>688 ft</td></tr>
      <tr><td>Fathom 71</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>725 ft</td></tr>
      <tr><td>Gale 71</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>762 ft</td></tr>
      <tr><td>Halyard 71</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>799 ft</td></tr>
      <tr><td>Ironside 71</td><td>Tug</td><td>Galveston</td><td>1980</td><td>836 ft</td></tr>
      <tr><td>Juniper 71</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>873 ft</td></tr>
      <tr><td>Kestrel 71</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>910 ft</td></tr>
      <tr><td>Lodestar 71</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>47 ft</td></tr>
      <tr><td>Mistral 71</td><td>Barge</td><td>Tampa</td><td>1966</td><td>84 ft</td></tr>
      <tr><td>Nautilus 71</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>121 ft</td></tr>
      <tr><td>Osprey 71</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>158 ft</td></tr>
      <tr><td>Pelican 71</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>195 ft</td></tr>
      <tr><td>Quarterdeck 71</td><td>Tug</td><td>Galveston</td><td>2018</td><td>232 ft</td></tr>
      <tr><td>Riptide 71</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>269 ft</td></tr>
      <tr><td>Sextant 71</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>306 ft</td></tr>
      <tr><td>Tern 71</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>343 ft</td></tr>
      <tr><td>Albatross 72</td><td>Barge</td><td>Tampa</td><td>2004</td><td>380 ft</td></tr>
      <tr><td>Bluefin 72</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>417 ft</td></tr>
      <tr><td>Cormorant 72</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>454 ft</td></tr>
      <tr><td>Dauntless 72</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>491 ft</td></tr>
      <tr><td>Ember 72</td><td>Tug</td><td>Galveston</td><td>1990</td><td>528 ft</td></tr>
      <tr><td>Fathom 72</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>565 ft</td></tr>
      <tr><td>Gale 72</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>602 ft</td></tr>
      <tr><td>Halyard 72</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>639 ft</td></tr>
      <tr><td>Ironside 72</td><td>Barge</td><td>Tampa</td><td>1976</td><td>676 ft</td></tr>
      <tr><td>Juniper 72</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>713 ft</td></tr>
      <tr><td>Kestrel 72</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>750 ft</td></tr>
      <tr><td>Lodestar 72</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>787 ft</td></tr>
      <tr><td>Mistral 72</td><td>Tug</td><td>Galveston</td><td>1962</td><td>824 ft</td></tr>
      <tr><td>Nautilus 72</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>861 ft</td></tr>
      <tr><td>Osprey 72</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>898 ft</td></tr>
      <tr><td>Pelican 72</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>935 ft</td></tr>
      <tr><td>Quarterdeck 72</td><td>Barge</td><td>Tampa</td><td>2014</td><td>72 ft</td></tr>
      <tr><td>Riptide 72</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>109 ft</td></tr>
      <tr><td>Sextant 72</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>146 ft</td></tr>
      <tr><td>Tern 72</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>183 ft</td></tr>
      <tr><td>Albatross 73</td><td>Tug</td><td>Galveston</td><td>2000</td><td>220 ft</td></tr>
      <tr><td>Bluefin 73</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>257 ft</td></tr>
      <tr><td>Cormorant 73</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>294 ft</td></tr>
      <tr><td>Dauntless 73</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>331 ft</td></tr>
      <tr><td>Ember 73</td><td>Barge</td><td>Tampa</td><td>1986</td><td>368 ft</td></tr>
      <tr><td>Fathom 73</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>405 ft</td></tr>
      <tr><td>Gale 73</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>442 ft</td></tr>
      <tr><td>Halyard 73</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>479 ft</td></tr>
      <tr><td>Ironside 73</td><td>Tug</td><td>Galveston</td><td>1972</td><td>516 ft</td></tr>
      <tr><td>Juniper 73</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>553 ft</td></tr>
      <tr><td>Kestrel 73</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>590 ft</td></tr>
      <tr><td>Lodestar 73</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>627 ft</td></tr>
      <tr><td>Mistral 73</td><td>Barge</td><td>Tampa</td><td>1958</td><td>664 ft</td></tr>
      <tr><td>Nautilus 73</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>701 ft</td></tr>
      <tr><td>Osprey 73</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>738 ft</td></tr>
      <tr><td>Pelican 73</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>775 ft</td></tr>
      <tr><td>Quarterdeck 73</td><td>Tug</td><td>Galveston</td><td>2010</td><td>812 ft</td></tr>
      <tr><td>Riptide 73</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>849 ft</td></tr>
      <tr><td>Sextant 73</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>886 ft</td></tr>
      <tr><td>Tern 73</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>923 ft</td></tr>
      <tr><td>Albatross 74</td><td>Barge</td><td>Tampa</td><td>1996</td><td>60 ft</td></tr>
      <tr><td>Bluefin 74</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>97 ft</td></tr>
      <tr><td>Cormorant 74</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>134 ft</td></tr>
      <tr><td>Dauntless 74</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>171 ft</td></tr>
      <tr><td>Ember 74</td><td>Tug</td><td>Galveston</td><td>1982</td><td>208 ft</td></tr>
      <tr><td>Fathom 74</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>245 ft</td></tr>
      <tr><td>Gale 74</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>282 ft</td></tr>
      <tr><td>Halyard 74</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>319 ft</td></tr>
      <tr><td>Ironside 74</td><td>Barge</td><td>Tampa</td><td>1968</td><td>356 ft</td></tr>
      <tr><td>Juniper 74</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>393 ft</td></tr>
      <tr><td>Kestrel 74</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>430 ft</td></tr>
      <tr><td>Lodestar 74</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>467 ft</td></tr>
      <tr><td>Mistral 74</td><td>Tug</td><td>Galveston</td><td>2020</td><td>504 ft</td></tr>
      <tr><td>Nautilus 74</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>541 ft</td></tr>
      <tr><td>Osprey 74</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>578 ft</td></tr>
      <tr><td>Pelican 74</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>615 ft</td></tr>
      <tr><td>Quarterdeck 74</td><td>Barge</td><td>Tampa</td><td>2006</td><td>652 ft</td></tr>
      <tr><td>Riptide 74</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>689 ft</td></tr>
      <tr><td>Sextant 74</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>726 ft</td></tr>
      <tr><td>Tern 74</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>763 ft</td></tr>
      <tr><td>Albatross 75</td><td>Tug</td><td>Galveston</td><td>1992</td><td>800 ft</td></tr>
      <tr><td>Bluefin 75</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>837 ft</td></tr>
      <tr><td>Cormorant 75</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>874 ft</td></tr>
      <tr><td>Dauntless 75</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>911 ft</td></tr>
      <tr><td>Ember 75</td><td>Barge</td><td>Tampa</td><td>1978</td><td>48 ft</td></tr>
      <tr><td>Fathom 75</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>85 ft</td></tr>
      <tr><td>Gale 75</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>122 ft</td></tr>
      <tr><td>Halyard 75</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>159 ft</td></tr>
      <tr><td>Ironside 75</td><td>Tug</td><td>Galveston</td><td>1964</td><td>196 ft</td></tr>
      <tr><td>Juniper 75</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>233 ft</td></tr>
      <tr><td>Kestrel 75</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>270 ft</td></tr>
      <tr><td>Lodestar 75</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>307 ft</td></tr>
      <tr><td>Mistral 75</td><td>Barge</td><td>Tampa</td><td>2016</td><td>344 ft</td></tr>
      <tr><td>Nautilus 75</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>381 ft</td></tr>
      <tr><td>Osprey 75</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>418 ft</td></tr>
      <tr><td>Pelican 75</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>455 ft</td></tr>
      <tr><td>Quarterdeck 75</td><td>Tug</td><td>Galveston</td><td>2002</td><td>492 ft</td></tr>
      <tr><td>Riptide 75</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>529 ft</td></tr>
      <tr><td>Sextant 75</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>566 ft</td></tr>
      <tr><td>Tern 75</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>603 ft</td></tr>
      <tr><td>Albatross 76</td><td>Barge</td><td>Tampa</td><td>1988</td><td>640 ft</td></tr>
      <tr><td>Bluefin 76</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>677 ft</td></tr>
      <tr><td>Cormorant 76</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>714 ft</td></tr>
      <tr><td>Dauntless 76</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>751 ft</td></tr>
      <tr><td>Ember 76</td><td>Tug</td><td>Galveston</td><td>1974</td><td>788 ft</td></tr>
      <tr><td>Fathom 76</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>825 ft</td></tr>
      <tr><td>Gale 76</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>862 ft</td></tr>
      <tr><td>Halyard 76</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>899 ft</td></tr>
      <tr><td>Ironside 76</td><td>Barge</td><td>Tampa</td><td>1960</td><td>936 ft</td></tr>
      <tr><td>Juniper 76</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>73 ft</td></tr>
      <tr><td>Kestrel 76</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>110 ft</td></tr>
      <tr><td>Lodestar 76</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>147 ft</td></tr>
      <tr><td>Mistral 76</td><td>Tug</td><td>Galveston</td><td>2012</td><td>184 ft</td></tr>
      <tr><td>Nautilus 76</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>221 ft</td></tr>
      <tr><td>Osprey 76</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>258 ft</td></tr>
      <tr><td>Pelican 76</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>295 ft</td></tr>
      <tr><td>Quarterdeck 76</td><td>Barge</td><td>Tampa</td><td>1998</td><td>332 ft</td></tr>
      <tr><td>Riptide 76</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>369 ft</td></tr>
      <tr><td>Sextant 76</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>406 ft</td></tr>
      <tr><td>Tern 76</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>443 ft</td></tr>
      <tr><td>Albatross 77</td><td>Tug</td><td>Galveston</td><td>1984</td><td>480 ft</td></tr>
      <tr><td>Bluefin 77</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>517 ft</td></tr>
      <tr><td>Cormorant 77</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>554 ft</td></tr>
      <tr><td>Dauntless 77</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>591 ft</td></tr>
      <tr><td>Ember 77</td><td>Barge</td><td>Tampa</td><td>1970</td><td>628 ft</td></tr>
      <tr><td>Fathom 77</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>665 ft</td></tr>
      <tr><td>Gale 77</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>702 ft</td></tr>
      <tr><td>Halyard 77</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>739 ft</td></tr>
      <tr><td>Ironside 77</td><td>Tug</td><td>Galveston</td><td>2022</td><td>776 ft</td></tr>
      <tr><td>Juniper 77</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>813 ft</td></tr>
      <tr><td>Kestrel 77</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>850 ft</td></tr>
      <tr><td>Lodestar 77</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>887 ft</td></tr>
      <tr><td>Mistral 77</td><td>Barge</td><td>Tampa</td><td>2008</td><td>924 ft</td></tr>
      <tr><td>Nautilus 77</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>61 ft</td></tr>
      <tr><td>Osprey 77</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>98 ft</td></tr>
      <tr><td>Pelican 77</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>135 ft</td></tr>
      <tr><td>Quarterdeck 77</td><td>Tug</td><td>Galveston</td><td>1994</td><td>172 ft</td></tr>
      <tr><td>Riptide 77</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>209 ft</td></tr>
      <tr><td>Sextant 77</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>246 ft</td></tr>
      <tr><td>Tern 77</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>283 ft</td></tr>
      <tr><td>Albatross 78</td><td>Barge</td><td>Tampa</td><td>1980</td><td>320 ft</td></tr>
      <tr><td>Bluefin 78</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>357 ft</td></tr>
      <tr><td>Cormorant 78</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>394 ft</td></tr>
      <tr><td>Dauntless 78</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>431 ft</td></tr>
      <tr><td>Ember 78</td><td>Tug</td><td>Galveston</td><td>1966</td><td>468 ft</td></tr>
      <tr><td>Fathom 78</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>505 ft</td></tr>
      <tr><td>Gale 78</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>542 ft</td></tr>
      <tr><td>Halyard 78</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>579 ft</td></tr>
      <tr><td>Ironside 78</td><td>Barge</td><td>Tampa</td><td>2018</td><td>616 ft</td></tr>
      <tr><td>Juniper 78</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>653 ft</td></tr>
      <tr><td>Kestrel 78</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>690 ft</td></tr>
      <tr><td>Lodestar 78</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>727 ft</td></tr>
      <tr><td>Mistral 78</td><td>Tug</td><td>Galveston</td><td>2004</td><td>764 ft</td></tr>
      <tr><td>Nautilus 78</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>801 ft</td></tr>
      <tr><td>Osprey 78</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>838 ft</td></tr>
      <tr><td>Pelican 78</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>875 ft</td></tr>
      <tr><td>Quarterdeck 78</td><td>Barge</td><td>Tampa</td><td>1990</td><td>912 ft</td></tr>
      <tr><td>Riptide 78</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>49 ft</td></tr>
      <tr><td>Sextant 78</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>86 ft</td></tr>
      <tr><td>Tern 78</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>123 ft</td></tr>
      <tr><td>Albatross 79</td><td>Tug</td><td>Galveston</td><td>1976</td><td>160 ft</td></tr>
      <tr><td>Bluefin 79</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>197 ft</td></tr>
      <tr><td>Cormorant 79</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>234 ft</td></tr>
      <tr><td>Dauntless 79</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>271 ft</td></tr>
      <tr><td>Ember 79</td><td>Barge</td><td>Tampa</td><td>1962</td><td>308 ft</td></tr>
      <tr><td>Fathom 79</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>345 ft</td></tr>
      <tr><td>Gale 79</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>382 ft</td></tr>
      <tr><td>Halyard 79</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>419 ft</td></tr>
      <tr><td>Ironside 79</td><td>Tug</td><td>Galveston</td><td>2014</td><td>456 ft</td></tr>
      <tr><td>Juniper 79</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>493 ft</td></tr>
      <tr><td>Kestrel 79</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>530 ft</td></tr>
      <tr><td>Lodestar 79</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>567 ft</td></tr>
      <tr><td>Mistral 79</td><td>Barge</td><td>Tampa</td><td>2000</td><td>604 ft</td></tr>
      <tr><td>Nautilus 79</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>641 ft</td></tr>
      <tr><td>Osprey 79</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>678 ft</td></tr>
      <tr><td>Pelican 79</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>715 ft</td></tr>
      <tr><td>Quarterdeck 79</td><td>Tug</td><td>Galveston</td><td>1986</td><td>752 ft</td></tr>
      <tr><td>Riptide 79</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>789 ft</td></tr>
      <tr><td>Sextant 79</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>826 ft</td></tr>
      <tr><td>Tern 79</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>863 ft</td></tr>
      <tr><td>Albatross 80</td><td>Barge</td><td>Tampa</td><td>1972</td><td>900 ft</td></tr>
      <tr><td>Bluefin 80</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>937 ft</td></tr>
      <tr><td>Cormorant 80</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>74 ft</td></tr>
      <tr><td>Dauntless 80</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>111 ft</td></tr>
      <tr><td>Ember 80</td><td>Tug</td><td>Galveston</td><td>1958</td><td>148 ft</td></tr>
      <tr><td>Fathom 80</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>185 ft</td></tr>
      <tr><td>Gale 80</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>222 ft</td></tr>
      <tr><td>Halyard 80</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>259 ft</td></tr>
      <tr><td>Ironside 80</td><td>Barge</td><td>Tampa</td><td>2010</td><td>296 ft</td></tr>
      <tr><td>Juniper 80</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>333 ft</td></tr>
      <tr><td>Kestrel 80</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>370 ft</td></tr>
      <tr><td>Lodestar 80</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>407 ft</td></tr>
      <tr><td>Mistral 80</td><td>Tug</td><td>Galveston</td><td>1996</td><td>444 ft</td></tr>
      <tr><td>Nautilus 80</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>481 ft</td></tr>
      <tr><td>Osprey 80</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>518 ft</td></tr>
      <tr><td>Pelican 80</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>555 ft</td></tr>
      <tr><td>Quarterdeck 80</td><td>Barge</td><td>Tampa</td><td>1982</td><td>592 ft</td></tr>
      <tr><td>Riptide 80</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>629 ft</td></tr>
      <tr><td>Sextant 80</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>666 ft</td></tr>
      <tr><td>Tern 80</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>703 ft</td></tr>
      <tr><td>Albatross 81</td><td>Tug</td><td>Galveston</td><td>1968</td><td>740 ft</td></tr>
      <tr><td>Bluefin 81</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>777 ft</td></tr>
      <tr><td>Cormorant 81</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>814 ft</td></tr>
      <tr><td>Dauntless 81</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>851 ft</td></tr>
      <tr><td>Ember 81</td><td>Barge</td><td>Tampa</td><td>2020</td><td>888 ft</td></tr>
      <tr><td>Fathom 81</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>925 ft</td></tr>
      <tr><td>Gale 81</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>62 ft</td></tr>
      <tr><td>Halyard 81</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>99 ft</td></tr>
      <tr><td>Ironside 81</td><td>Tug</td><td>Galveston</td><td>2006</td><td>136 ft</td></tr>
      <tr><td>Juniper 81</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>173 ft</td></tr>
      <tr><td>Kestrel 81</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>210 ft</td></tr>
      <tr><td>Lodestar 81</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>247 ft</td></tr>
      <tr><td>Mistral 81</td><td>Barge</td><td>Tampa</td><td>1992</td><td>284 ft</td></tr>
      <tr><td>Nautilus 81</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>321 ft</td></tr>
      <tr><td>Osprey 81</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>358 ft</td></tr>
      <tr><td>Pelican 81</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>395 ft</td></tr>
      <tr><td>Quarterdeck 81</td><td>Tug</td><td>Galveston</td><td>1978</td><td>432 ft</td></tr>
      <tr><td>Riptide 81</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>469 ft</td></tr>
      <tr><td>Sextant 81</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>506 ft</td></tr>
      <tr><td>Tern 81</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>543 ft</td></tr>
      <tr><td>Albatross 82</td><td>Barge</td><td>Tampa</td><td>1964</td><td>580 ft</td></tr>
      <tr><td>Bluefin 82</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>617 ft</td></tr>
      <tr><td>Cormorant 82</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>654 ft</td></tr>
      <tr><td>Dauntless 82</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>691 ft</td></tr>
      <tr><td>Ember 82</td><td>Tug</td><td>Galveston</td><td>2016</td><td>728 ft</td></tr>
      <tr><td>Fathom 82</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>765 ft</td></tr>
      <tr><td>Gale 82</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>802 ft</td></tr>
      <tr><td>Halyard 82</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>839 ft</td></tr>
      <tr><td>Ironside 82</td><td>Barge</td><td>Tampa</td><td>2002</td><td>876 ft</td></tr>
      <tr><td>Juniper 82</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>913 ft</td></tr>
      <tr><td>Kestrel 82</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>50 ft</td></tr>
      <tr><td>Lodestar 82</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>87 ft</td></tr>
      <tr><td>Mistral 82</td><td>Tug</td><td>Galveston</td><td>1988</td><td>124 ft</td></tr>
      <tr><td>Nautilus 82</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>161 ft</td></tr>
      <tr><td>Osprey 82</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>198 ft</td></tr>
      <tr><td>Pelican 82</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>235 ft</td></tr>
      <tr><td>Quarterdeck 82</td><td>Barge</td><td>Tampa</td><td>1974</td><td>272 ft</td></tr>
      <tr><td>Riptide 82</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>309 ft</td></tr>
      <tr><td>Sextant 82</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>346 ft</td></tr>
      <tr><td>Tern 82</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>383 ft</td></tr>
      <tr><td>Albatross 83</td><td>Tug</td><td>Galveston</td><td>1960</td><td>420 ft</td></tr>
      <tr><td>Bluefin 83</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>457 ft</td></tr>
      <tr><td>Cormorant 83</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>494 ft</td></tr>
      <tr><td>Dauntless 83</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>531 ft</td></tr>
      <tr><td>Ember 83</td><td>Barge</td><td>Tampa</td><td>2012</td><td>568 ft</td></tr>
      <tr><td>Fathom 83</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>605 ft</td></tr>
      <tr><td>Gale 83</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>642 ft</td></tr>
      <tr><td>Halyard 83</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>679 ft</td></tr>
      <tr><td>Ironside 83</td><td>Tug</td><td>Galveston</td><td>1998</td><td>716 ft</td></tr>
      <tr><td>Juniper 83</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>753 ft</td></tr>
      <tr><td>Kestrel 83</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>790 ft</td></tr>
      <tr><td>Lodestar 83</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>827 ft</td></tr>
      <tr><td>Mistral 83</td><td>Barge</td><td>Tampa</td><td>1984</td><td>864 ft</td></tr>
      <tr><td>Nautilus 83</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>901 ft</td></tr>
      <tr><td>Osprey 83</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>938 ft</td></tr>
      <tr><td>Pelican 83</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>75 ft</td></tr>
      <tr><td>Quarterdeck 83</td><td>Tug</td><td>Galveston</td><td>1970</td><td>112 ft</td></tr>
      <tr><td>Riptide 83</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>149 ft</td></tr>
      <tr><td>Sextant 83</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>186 ft</td></tr>
      <tr><td>Tern 83</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>223 ft</td></tr>
      <tr><td>Albatross 84</td><td>Barge</td><td>Tampa</td><td>2022</td><td>260 ft</td></tr>
      <tr><td>Bluefin 84</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>297 ft</td></tr>
      <tr><td>Cormorant 84</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>334 ft</td></tr>
      <tr><td>Dauntless 84</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>371 ft</td></tr>
      <tr><td>Ember 84</td><td>Tug</td><td>Galveston</td><td>2008</td><td>408 ft</td></tr>
      <tr><td>Fathom 84</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>445 ft</td></tr>
      <tr><td>Gale 84</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>482 ft</td></tr>
      <tr><td>Halyard 84</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>519 ft</td></tr>
      <tr><td>Ironside 84</td><td>Barge</td><td>Tampa</td><td>1994</td><td>556 ft</td></tr>
      <tr><td>Juniper 84</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>593 ft</td></tr>
      <tr><td>Kestrel 84</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>630 ft</td></tr>
      <tr><td>Lodestar 84</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>667 ft</td></tr>
      <tr><td>Mistral 84</td><td>Tug</td><td>Galveston</td><td>1980</td><td>704 ft</td></tr>
      <tr><td>Nautilus 84</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>741 ft</td></tr>
      <tr><td>Osprey 84</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>778 ft</td></tr>
      <tr><td>Pelican 84</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>815 ft</td></tr>
      <tr><td>Quarterdeck 84</td><td>Barge</td><td>Tampa</td><td>1966</td><td>852 ft</td></tr>
      <tr><td>Riptide 84</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>889 ft</td></tr>
      <tr><td>Sextant 84</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>926 ft</td></tr>
      <tr><td>Tern 84</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>63 ft</td></tr>
      <tr><td>Albatross 85</td><td>Tug</td><td>Galveston</td><td>2018</td><td>100 ft</td></tr>
      <tr><td>Bluefin 85</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>137 ft</td></tr>
      <tr><td>Cormorant 85</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>174 ft</td></tr>
      <tr><td>Dauntless 85</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>211 ft</td></tr>
      <tr><td>Ember 85</td><td>Barge</td><td>Tampa</td><td>2004</td><td>248 ft</td></tr>
      <tr><td>Fathom 85</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>285 ft</td></tr>
      <tr><td>Gale 85</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>322 ft</td></tr>
      <tr><td>Halyard 85</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>359 ft</td></tr>
      <tr><td>Ironside 85</td><td>Tug</td><td>Galveston</td><td>1990</td><td>396 ft</td></tr>
      <tr><td>Juniper 85</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>433 ft</td></tr>
      <tr><td>Kestrel 85</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>470 ft</td></tr>
      <tr><td>Lodestar 85</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>507 ft</td></tr>
      <tr><td>Mistral 85</td><td>Barge</td><td>Tampa</td><td>1976</td><td>544 ft</td></tr>
      <tr><td>Nautilus 85</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>581 ft</td></tr>
      <tr><td>Osprey 85</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>618 ft</td></tr>
      <tr><td>Pelican 85</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>655 ft</td></tr>
      <tr><td>Quarterdeck 85</td><td>Tug</td><td>Galveston</td><td>1962</td><td>692 ft</td></tr>
      <tr><td>Riptide 85</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>729 ft</td></tr>
      <tr><td>Sextant 85</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>766 ft</td></tr>
      <tr><td>Tern 85</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>803 ft</td></tr>
      <tr><td>Albatross 86</td><td>Barge</td><td>Tampa</td><td>2014</td><td>840 ft</td></tr>
      <tr><td>Bluefin 86</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>877 ft</td></tr>
      <tr><td>Cormorant 86</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>914 ft</td></tr>
      <tr><td>Dauntless 86</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>51 ft</td></tr>
      <tr><td>Ember 86</td><td>Tug</td><td>Galveston</td><td>2000</td><td>88 ft</td></tr>
      <tr><td>Fathom 86</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>125 ft</td></tr>
      <tr><td>Gale 86</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>162 ft</td></tr>
      <tr><td>Halyard 86</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>199 ft</td></tr>
      <tr><td>Ironside 86</td><td>Barge</td><td>Tampa</td><td>1986</td><td>236 ft</td></tr>
      <tr><td>Juniper 86</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>273 ft</td></tr>
      <tr><td>Kestrel 86</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>310 ft</td></tr>
      <tr><td>Lodestar 86</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>347 ft</td></tr>
      <tr><td>Mistral 86</td><td>Tug</td><td>Galveston</td><td>1972</td><td>384 ft</td></tr>
      <tr><td>Nautilus 86</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>421 ft</td></tr>
      <tr><td>Osprey 86</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>458 ft</td></tr>
      <tr><td>Pelican 86</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>495 ft</td></tr>
      <tr><td>Quarterdeck 86</td><td>Barge</td><td>Tampa</td><td>1958</td><td>532 ft</td></tr>
      <tr><td>Riptide 86</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>569 ft</td></tr>
      <tr><td>Sextant 86</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>606 ft</td></tr>
      <tr><td>Tern 86</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>643 ft</td></tr>
      <tr><td>Albatross 87</td><td>Tug</td><td>Galveston</td><td>2010</td><td>680 ft</td></tr>
      <tr><td>Bluefin 87</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>717 ft</td></tr>
      <tr><td>Cormorant 87</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>754 ft</td></tr>
      <tr><td>Dauntless 87</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>791 ft</td></tr>
      <tr><td>Ember 87</td><td>Barge</td><td>Tampa</td><td>1996</td><td>828 ft</td></tr>
      <tr><td>Fathom 87</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>865 ft</td></tr>
      <tr><td>Gale 87</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>902 ft</td></tr>
      <tr><td>Halyard 87</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>939 ft</td></tr>
      <tr><td>Ironside 87</td><td>Tug</td><td>Galveston</td><td>1982</td><td>76 ft</td></tr>
      <tr><td>Juniper 87</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>113 ft</td></tr>
      <tr><td>Kestrel 87</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>150 ft</td></tr>
      <tr><td>Lodestar 87</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>187 ft</td></tr>
      <tr><td>Mistral 87</td><td>Barge</td><td>Tampa</td><td>1968</td><td>224 ft</td></tr>
      <tr><td>Nautilus 87</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>261 ft</td></tr>
      <tr><td>Osprey 87</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>298 ft</td></tr>
      <tr><td>Pelican 87</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>335 ft</td></tr>
      <tr><td>Quarterdeck 87</td><td>Tug</td><td>Galveston</td><td>2020</td><td>372 ft</td></tr>
      <tr><td>Riptide 87</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>409 ft</td></tr>
      <tr><td>Sextant 87</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>446 ft</td></tr>
      <tr><td>Tern 87</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>483 ft</td></tr>
      <tr><td>Albatross 88</td><td>Barge</td><td>Tampa</td><td>2006</td><td>520 ft</td></tr>
      <tr><td>Bluefin 88</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>557 ft</td></tr>
      <tr><td>Cormorant 88</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>594 ft</td></tr>
      <tr><td>Dauntless 88</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>631 ft</td></tr>
      <tr><td>Ember 88</td><td>Tug</td><td>Galveston</td><td>1992</td><td>668 ft</td></tr>
      <tr><td>Fathom 88</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>705 ft</td></tr>
      <tr><td>Gale 88</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>742 ft</td></tr>
      <tr><td>Halyard 88</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>779 ft</td></tr>
      <tr><td>Ironside 88</td><td>Barge</td><td>Tampa</td><td>1978</td><td>816 ft</td></tr>
      <tr><td>Juniper 88</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>853 ft</td></tr>
      <tr><td>Kestrel 88</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>890 ft</td></tr>
      <tr><td>Lodestar 88</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>927 ft</td></tr>
      <tr><td>Mistral 88</td><td>Tug</td><td>Galveston</td><td>1964</td><td>64 ft</td></tr>
      <tr><td>Nautilus 88</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>101 ft</td></tr>
      <tr><td>Osprey 88</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>138 ft</td></tr>
      <tr><td>Pelican 88</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>175 ft</td></tr>
      <tr><td>Quarterdeck 88</td><td>Barge</td><td>Tampa</td><td>2016</td><td>212 ft</td></tr>
      <tr><td>Riptide 88</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>249 ft</td></tr>
      <tr><td>Sextant 88</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>286 ft</td></tr>
      <tr><td>Tern 88</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>323 ft</td></tr>
      <tr><td>Albatross 89</td><td>Tug</td><td>Galveston</td><td>2002</td><td>360 ft</td></tr>
      <tr><td>Bluefin 89</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>397 ft</td></tr>
      <tr><td>Cormorant 89</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>434 ft</td></tr>
      <tr><td>Dauntless 89</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>471 ft</td></tr>
      <tr><td>Ember 89</td><td>Barge</td><td>Tampa</td><td>1988</td><td>508 ft</td></tr>
      <tr><td>Fathom 89</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>545 ft</td></tr>
      <tr><td>Gale 89</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>582 ft</td></tr>
      <tr><td>Halyard 89</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>619 ft</td></tr>
      <tr><td>Ironside 89</td><td>Tug</td><td>Galveston</td><td>1974</td><td>656 ft</td></tr>
      <tr><td>Juniper 89</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>693 ft</td></tr>
      <tr><td>Kestrel 89</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>730 ft</td></tr>
      <tr><td>Lodestar 89</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>767 ft</td></tr>
      <tr><td>Mistral 89</td><td>Barge</td><td>Tampa</td><td>1960</td><td>804 ft</td></tr>
      <tr><td>Nautilus 89</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>841 ft</td></tr>
      <tr><td>Osprey 89</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>878 ft</td></tr>
      <tr><td>Pelican 89</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>915 ft</td></tr>
      <tr><td>Quarterdeck 89</td><td>Tug</td><td>Galveston</td><td>2012</td><td>52 ft</td></tr>
      <tr><td>Riptide 89</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>89 ft</td></tr>
      <tr><td>Sextant 89</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>126 ft</td></tr>
      <tr><td>Tern 89</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>163 ft</td></tr>
      <tr><td>Albatross 90</td><td>Barge</td><td>Tampa</td><td>1998</td><td>200 ft</td></tr>
      <tr><td>Bluefin 90</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>237 ft</td></tr>
      <tr><td>Cormorant 90</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>274 ft</td></tr>
      <tr><td>Dauntless 90</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>311 ft</td></tr>
      <tr><td>Ember 90</td><td>Tug</td><td>Galveston</td><td>1984</td><td>348 ft</td></tr>
      <tr><td>Fathom 90</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>385 ft</td></tr>
      <tr><td>Gale 90</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>422 ft</td></tr>
      <tr><td>Halyard 90</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>459 ft</td></tr>
      <tr><td>Ironside 90</td><td>Barge</td><td>Tampa</td><td>1970</td><td>496 ft</td></tr>
      <tr><td>Juniper 90</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>533 ft</td></tr>
      <tr><td>Kestrel 90</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>570 ft</td></tr>
      <tr><td>Lodestar 90</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>607 ft</td></tr>
      <tr><td>Mistral 90</td><td>Tug</td><td>Galveston</td><td>2022</td><td>644 ft</td></tr>
      <tr><td>Nautilus 90</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>681 ft</td></tr>
      <tr><td>Osprey 90</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>718 ft</td></tr>
      <tr><td>Pelican 90</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>755 ft</td></tr>
      <tr><td>Quarterdeck 90</td><td>Barge</td><td>Tampa</td><td>2008</td><td>792 ft</td></tr>
      <tr><td>Riptide 90</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>829 ft</td></tr>
      <tr><td>Sextant 90</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>866 ft</td></tr>
      <tr><td>Tern 90</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>903 ft</td></tr>
      <tr><td>Albatross 91</td><td>Tug</td><td>Galveston</td><td>1994</td><td>40 ft</td></tr>
      <tr><td>Bluefin 91</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>77 ft</td></tr>
      <tr><td>Cormorant 91</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>114 ft</td></tr>
      <tr><td>Dauntless 91</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>151 ft</td></tr>
      <tr><td>Ember 91</td><td>Barge</td><td>Tampa</td><td>1980</td><td>188 ft</td></tr>
      <tr><td>Fathom 91</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>225 ft</td></tr>
      <tr><td>Gale 91</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>262 ft</td></tr>
      <tr><td>Halyard 91</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>299 ft</td></tr>
      <tr><td>Ironside 91</td><td>Tug</td><td>Galveston</td><td>1966</td><td>336 ft</td></tr>
      <tr><td>Juniper 91</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>373 ft</td></tr>
      <tr><td>Kestrel 91</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>410 ft</td></tr>
      <tr><td>Lodestar 91</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>447 ft</td></tr>
      <tr><td>Mistral 91</td><td>Barge</td><td>Tampa</td><td>2018</td><td>484 ft</td></tr>
      <tr><td>Nautilus 91</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>521 ft</td></tr>
      <tr><td>Osprey 91</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>558 ft</td></tr>
      <tr><td>Pelican 91</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>595 ft</td></tr>
      <tr><td>Quarterdeck 91</td><td>Tug</td><td>Galveston</td><td>2004</td><td>632 ft</td></tr>
      <tr><td>Riptide 91</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>669 ft</td></tr>
      <tr><td>Sextant 91</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>706 ft</td></tr>
      <tr><td>Tern 91</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>743 ft</td></tr>
      <tr><td>Albatross 92</td><td>Barge</td><td>Tampa</td><td>1990</td><td>780 ft</td></tr>
      <tr><td>Bluefin 92</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>817 ft</td></tr>
      <tr><td>Cormorant 92</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>854 ft</td></tr>
      <tr><td>Dauntless 92</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>891 ft</td></tr>
      <tr><td>Ember 92</td><td>Tug</td><td>Galveston</td><td>1976</td><td>928 ft</td></tr>
      <tr><td>Fathom 92</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>65 ft</td></tr>
      <tr><td>Gale 92</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>102 ft</td></tr>
      <tr><td>Halyard 92</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>139 ft</td></tr>
      <tr><td>Ironside 92</td><td>Barge</td><td>Tampa</td><td>1962</td><td>176 ft</td></tr>
      <tr><td>Juniper 92</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>213 ft</td></tr>
      <tr><td>Kestrel 92</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>250 ft</td></tr>
      <tr><td>Lodestar 92</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>287 ft</td></tr>
      <tr><td>Mistral 92</td><td>Tug</td><td>Galveston</td><td>2014</td><td>324 ft</td></tr>
      <tr><td>Nautilus 92</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>361 ft</td></tr>
      <tr><td>Osprey 92</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>398 ft</td></tr>
      <tr><td>Pelican 92</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>435 ft</td></tr>
      <tr><td>Quarterdeck 92</td><td>Barge</td><td>Tampa</td><td>2000</td><td>472 ft</td></tr>
      <tr><td>Riptide 92</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>509 ft</td></tr>
      <tr><td>Sextant 92</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>546 ft</td></tr>
      <tr><td>Tern 92</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>583 ft</td></tr>
      <tr><td>Albatross 93</td><td>Tug</td><td>Galveston</td><td>1986</td><td>620 ft</td></tr>
      <tr><td>Bluefin 93</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>657 ft</td></tr>
      <tr><td>Cormorant 93</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>694 ft</td></tr>
      <tr><td>Dauntless 93</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>731 ft</td></tr>
      <tr><td>Ember 93</td><td>Barge</td><td>Tampa</td><td>1972</td><td>768 ft</td></tr>
      <tr><td>Fathom 93</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>805 ft</td></tr>
      <tr><td>Gale 93</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>842 ft</td></tr>
      <tr><td>Halyard 93</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>879 ft</td></tr>
      <tr><td>Ironside 93</td><td>Tug</td><td>Galveston</td><td>1958</td><td>916 ft</td></tr>
      <tr><td>Juniper 93</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>53 ft</td></tr>
      <tr><td>Kestrel 93</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>90 ft</td></tr>
      <tr><td>Lodestar 93</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>127 ft</td></tr>
      <tr><td>Mistral 93</td><td>Barge</td><td>Tampa</td><td>2010</td><td>164 ft</td></tr>
      <tr><td>Nautilus 93</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>201 ft</td></tr>
      <tr><td>Osprey 93</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>238 ft</td></tr>
      <tr><td>Pelican 93</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>275 ft</td></tr>
      <tr><td>Quarterdeck 93</td><td>Tug</td><td>Galveston</td><td>1996</td><td>312 ft</td></tr>
      <tr><td>Riptide 93</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>349 ft</td></tr>
      <tr><td>Sextant 93</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>386 ft</td></tr>
      <tr><td>Tern 93</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>423 ft</td></tr>
      <tr><td>Albatross 94</td><td>Barge</td><td>Tampa</td><td>1982</td><td>460 ft</td></tr>
      <tr><td>Bluefin 94</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>497 ft</td></tr>
      <tr><td>Cormorant 94</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>534 ft</td></tr>
      <tr><td>Dauntless 94</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>571 ft</td></tr>
      <tr><td>Ember 94</td><td>Tug</td><td>Galveston</td><td>1968</td><td>608 ft</td></tr>
      <tr><td>Fathom 94</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>645 ft</td></tr>
      <tr><td>Gale 94</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>682 ft</td></tr>
      <tr><td>Halyard 94</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>719 ft</td></tr>
      <tr><td>Ironside 94</td><td>Barge</td><td>Tampa</td><td>2020</td><td>756 ft</td></tr>
      <tr><td>Juniper 94</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>793 ft</td></tr>
      <tr><td>Kestrel 94</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>830 ft</td></tr>
      <tr><td>Lodestar 94</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>867 ft</td></tr>
      <tr><td>Mistral 94</td><td>Tug</td><td>Galveston</td><td>2006</td><td>904 ft</td></tr>
      <tr><td>Nautilus 94</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>41 ft</td></tr>
      <tr><td>Osprey 94</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>78 ft</td></tr>
      <tr><td>Pelican 94</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>115 ft</td></tr>
      <tr><td>Quarterdeck 94</td><td>Barge</td><td>Tampa</td><td>1992</td><td>152 ft</td></tr>
      <tr><td>Riptide 94</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>189 ft</td></tr>
      <tr><td>Sextant 94</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>226 ft</td></tr>
      <tr><td>Tern 94</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>263 ft</td></tr>
      <tr><td>Albatross 95</td><td>Tug</td><td>Galveston</td><td>1978</td><td>300 ft</td></tr>
      <tr><td>Bluefin 95</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>337 ft</td></tr>
      <tr><td>Cormorant 95</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>374 ft</td></tr>
      <tr><td>Dauntless 95</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>411 ft</td></tr>
      <tr><td>Ember 95</td><td>Barge</td><td>Tampa</td><td>1964</td><td>448 ft</td></tr>
      <tr><td>Fathom 95</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>485 ft</td></tr>
      <tr><td>Gale 95</td><td>Trawler</td><td>Mobile</td><td>1990</td><td>522 ft</td></tr>
      <tr><td>Halyard 95</td><td>Ferry</td><td>New Orleans</td><td>2003</td><td>559 ft</td></tr>
      <tr><td>Ironside 95</td><td>Tug</td><td>Galveston</td><td>2016</td><td>596 ft</td></tr>
      <tr><td>Juniper 95</td><td>Ketch</td><td>Pensacola</td><td>1963</td><td>633 ft</td></tr>
      <tr><td>Kestrel 95</td><td>Container ship</td><td>Biloxi</td><td>1976</td><td>670 ft</td></tr>
      <tr><td>Lodestar 95</td><td>Pilot boat</td><td>Corpus Christi</td><td>1989</td><td>707 ft</td></tr>
      <tr><td>Mistral 95</td><td>Barge</td><td>Tampa</td><td>2002</td><td>744 ft</td></tr>
      <tr><td>Nautilus 95</td><td>Schooner</td><td>Port Arthur</td><td>2015</td><td>781 ft</td></tr>
      <tr><td>Osprey 95</td><td>Trawler</td><td>Mobile</td><td>1962</td><td>818 ft</td></tr>
      <tr><td>Pelican 95</td><td>Ferry</td><td>New Orleans</td><td>1975</td><td>855 ft</td></tr>
      <tr><td>Quarterdeck 95</td><td>Tug</td><td>Galveston</td><td>1988</td><td>892 ft</td></tr>
      <tr><td>Riptide 95</td><td>Ketch</td><td>Pensacola</td><td>2001</td><td>929 ft</td></tr>
      <tr><td>Sextant 95</td><td>Container ship</td><td>Biloxi</td><td>2014</td><td>66 ft</td></tr>
      <tr><td>Tern 95</td><td>Pilot boat</td><td>Corpus Christi</td><td>1961</td><td>103 ft</td></tr>
      <tr><td>Albatross 96</td><td>Barge</td><td>Tampa</td><td>1974</td><td>140 ft</td></tr>
      <tr><td>Bluefin 96</td><td>Schooner</td><td>Port Arthur</td><td>1987</td><td>177 ft</td></tr>
      <tr><td>Cormorant 96</td><td>Trawler</td><td>Mobile</td><td>2000</td><td>214 ft</td></tr>
      <tr><td>Dauntless 96</td><td>Ferry</td><td>New Orleans</td><td>2013</td><td>251 ft</td></tr>
      <tr><td>Ember 96</td><td>Tug</td><td>Galveston</td><td>1960</td><td>288 ft</td></tr>
      <tr><td>Fathom 96</td><td>Ketch</td><td>Pensacola</td><td>1973</td><td>325 ft</td></tr>
      <tr><td>Gale 96</td><td>Container ship</td><td>Biloxi</td><td>1986</td><td>362 ft</td></tr>
      <tr><td>Halyard 96</td><td>Pilot boat</td><td>Corpus Christi</td><td>1999</td><td>399 ft</td></tr>
      <tr><td>Ironside 96</td><td>Barge</td><td>Tampa</td><td>2012</td><td>436 ft</td></tr>
      <tr><td>Juniper 96</td><td>Schooner</td><td>Port Arthur</td><td>1959</td><td>473 ft</td></tr>
      <tr><td>Kestrel 96</td><td>Trawler</td><td>Mobile</td><td>1972</td><td>510 ft</td></tr>
      <tr><td>Lodestar 96</td><td>Ferry</td><td>New Orleans</td><td>1985</td><td>547 ft</td></tr>
      <tr><td>Mistral 96</td><td>Tug</td><td>Galveston</td><td>1998</td><td>584 ft</td></tr>
      <tr><td>Nautilus 96</td><td>Ketch</td><td>Pensacola</td><td>2011</td><td>621 ft</td></tr>
      <tr><td>Osprey 96</td><td>Container ship</td><td>Biloxi</td><td>1958</td><td>658 ft</td></tr>
      <tr><td>Pelican 96</td><td>Pilot boat</td><td>Corpus Christi</td><td>1971</td><td>695 ft</td></tr>
      <tr><td>Quarterdeck 96</td><td>Barge</td><td>Tampa</td><td>1984</td><td>732 ft</td></tr>
      <tr><td>Riptide 96</td><td>Schooner</td><td>Port Arthur</td><td>1997</td><td>769 ft</td></tr>
      <tr><td>Sextant 96</td><td>Trawler</td><td>Mobile</td><td>2010</td><td>806 ft</td></tr>
      <tr><td>Tern 96</td><td>Ferry</td><td>New Orleans</td><td>2023</td><td>843 ft</td></tr>
      <tr><td>Albatross 97</td><td>Tug</td><td>Galveston</td><td>1970</td><td>880 ft</td></tr>
      <tr><td>Bluefin 97</td><td>Ketch</td><td>Pensacola</td><td>1983</td><td>917 ft</td></tr>
      <tr><td>Cormorant 97</td><td>Container ship</td><td>Biloxi</td><td>1996</td><td>54 ft</td></tr>
      <tr><td>Dauntless 97</td><td>Pilot boat</td><td>Corpus Christi</td><td>2009</td><td>91 ft</td></tr>
      <tr><td>Ember 97</td><td>Barge</td><td>Tampa</td><td>2022</td><td>128 ft</td></tr>
      <tr><td>Fathom 97</td><td>Schooner</td><td>Port Arthur</td><td>1969</td><td>165 ft</td></tr>
      <tr><td>Gale 97</td><td>Trawler</td><td>Mobile</td><td>1982</td><td>202 ft</td></tr>
      <tr><td>Halyard 97</td><td>Ferry</td><td>New Orleans</td><td>1995</td><td>239 ft</td></tr>
      <tr><td>Ironside 97</td><td>Tug</td><td>Galveston</td><td>2008</td><td>276 ft</td></tr>
      <tr><td>Juniper 97</td><td>Ketch</td><td>Pensacola</td><td>2021</td><td>313 ft</td></tr>
      <tr><td>Kestrel 97</td><td>Container ship</td><td>Biloxi</td><td>1968</td><td>350 ft</td></tr>
      <tr><td>Lodestar 97</td><td>Pilot boat</td><td>Corpus Christi</td><td>1981</td><td>387 ft</td></tr>
      <tr><td>Mistral 97</td><td>Barge</td><td>Tampa</td><td>1994</td><td>424 ft</td></tr>
      <tr><td>Nautilus 97</td><td>Schooner</td><td>Port Arthur</td><td>2007</td><td>461 ft</td></tr>
      <tr><td>Osprey 97</td><td>Trawler</td><td>Mobile</td><td>2020</td><td>498 ft</td></tr>
      <tr><td>Pelican 97</td><td>Ferry</td><td>New Orleans</td><td>1967</td><td>535 ft</td></tr>
      <tr><td>Quarterdeck 97</td><td>Tug</td><td>Galveston</td><td>1980</td><td>572 ft</td></tr>
      <tr><td>Riptide 97</td><td>Ketch</td><td>Pensacola</td><td>1993</td><td>609 ft</td></tr>
      <tr><td>Sextant 97</td><td>Container ship</td><td>Biloxi</td><td>2006</td><td>646 ft</td></tr>
      <tr><td>Tern 97</td><td>Pilot boat</td><td>Corpus Christi</td><td>2019</td><td>683 ft</td></tr>
      <tr><td>Albatross 98</td><td>Barge</td><td>Tampa</td><td>1966</td><td>720 ft</td></tr>
      <tr><td>Bluefin 98</td><td>Schooner</td><td>Port Arthur</td><td>1979</td><td>757 ft</td></tr>
      <tr><td>Cormorant 98</td><td>Trawler</td><td>Mobile</td><td>1992</td><td>794 ft</td></tr>
      <tr><td>Dauntless 98</td><td>Ferry</td><td>New Orleans</td><td>2005</td><td>831 ft</td></tr>
      <tr><td>Ember 98</td><td>Tug</td><td>Galveston</td><td>2018</td><td>868 ft</td></tr>
      <tr><td>Fathom 98</td><td>Ketch</td><td>Pensacola</td><td>1965</td><td>905 ft</td></tr>
      <tr><td>Gale 98</td><td>Container ship</td><td>Biloxi</td><td>1978</td><td>42 ft</td></tr>
      <tr><td>Halyard 98</td><td>Pilot boat</td><td>Corpus Christi</td><td>1991</td><td>79 ft</td></tr>
      <tr><td>Ironside 98</td><td>Barge</td><td>Tampa</td><td>2004</td><td>116 ft</td></tr>
      <tr><td>Juniper 98</td><td>Schooner</td><td>Port Arthur</td><td>2017</td><td>153 ft</td></tr>
      <tr><td>Kestrel 98</td><td>Trawler</td><td>Mobile</td><td>1964</td><td>190 ft</td></tr>
      <tr><td>Lodestar 98</td><td>Ferry</td><td>New Orleans</td><td>1977</td><td>227 ft</td></tr>
      <tr><td>Mistral 98</td><td>Tug</td><td>Galveston</td><td>1990</td><td>264 ft</td></tr>
      <tr><td>Nautilus 98</td><td>Ketch</td><td>Pensacola</td><td>2003</td><td>301 ft</td></tr>
      <tr><td>Osprey 98</td><td>Container ship</td><td>Biloxi</td><td>2016</td><td>338 ft</td></tr>
      <tr><td>Pelican 98</td><td>Pilot boat</td><td>Corpus Christi</td><td>1963</td><td>375 ft</td></tr>
      <tr><td>Quarterdeck 98</td><td>Barge</td><td>Tampa</td><td>1976</td><td>412 ft</td></tr>
      <tr><td>Riptide 98</td><td>Schooner</td><td>Port Arthur</td><td>1989</td><td>449 ft</td></tr>
      <tr><td>Sextant 98</td><td>Trawler</td><td>Mobile</td><td>2002</td><td>486 ft</td></tr>
      <tr><td>Tern 98</td><td>Ferry</td><td>New Orleans</td><td>2015</td><td>523 ft</td></tr>
      <tr><td>Albatross 99</td><td>Tug</td><td>Galveston</td><td>1962</td><td>560 ft</td></tr>
      <tr><td>Bluefin 99</td><td>Ketch</td><td>Pensacola</td><td>1975</td><td>597 ft</td></tr>
      <tr><td>Cormorant 99</td><td>Container ship</td><td>Biloxi</td><td>1988</td><td>634 ft</td></tr>
      <tr><td>Dauntless 99</td><td>Pilot boat</td><td>Corpus Christi</td><td>2001</td><td>671 ft</td></tr>
      <tr><td>Ember 99</td><td>Barge</td><td>Tampa</td><td>2014</td><td>708 ft</td></tr>
      <tr><td>Fathom 99</td><td>Schooner</td><td>Port Arthur</td><td>1961</td><td>745 ft</td></tr>
      <tr><td>Gale 99</td><td>Trawler</td><td>Mobile</td><td>1974</td><td>782 ft</td></tr>
      <tr><td>Halyard 99</td><td>Ferry</td><td>New Orleans</td><td>1987</td><td>819 ft</td></tr>
      <tr><td>Ironside 99</td><td>Tug</td><td>Galveston</td><td>2000</td><td>856 ft</td></tr>
      <tr><td>Juniper 99</td><td>Ketch</td><td>Pensacola</td><td>2013</td><td>893 ft</td></tr>
      <tr><td>Kestrel 99</td><td>Container ship</td><td>Biloxi</td><td>1960</td><td>930 ft</td></tr>
      <tr><td>Lodestar 99</td><td>Pilot boat</td><td>Corpus Christi</td><td>1973</td><td>67 ft</td></tr>
      <tr><td>Mistral 99</td><td>Barge</td><td>Tampa</td><td>1986</td><td>104 ft</td></tr>
      <tr><td>Nautilus 99</td><td>Schooner</td><td>Port Arthur</td><td>1999</td><td>141 ft</td></tr>
      <tr><td>Osprey 99</td><td>Trawler</td><td>Mobile</td><td>2012</td><td>178 ft</td></tr>
      <tr><td>Pelican 99</td><td>Ferry</td><td>New Orleans</td><td>1959</td><td>215 ft</td></tr>
      <tr><td>Quarterdeck 99</td><td>Tug</td><td>Galveston</td><td>1972</td><td>252 ft</td></tr>
      <tr><td>Riptide 99</td><td>Ketch</td><td>Pensacola</td><td>1985</td><td>289 ft</td></tr>
      <tr><td>Sextant 99</td><td>Container ship</td><td>Biloxi</td><td>1998</td><td>326 ft</td></tr>
      <tr><td>Tern 99</td><td>Pilot boat</td><td>Corpus Christi</td><td>2011</td><td>363 ft</td></tr>
      <tr><td>Albatross 100</td><td>Barge</td><td>Tampa</td><td>1958</td><td>400 ft</td></tr>
      <tr><td>Bluefin 100</td><td>Schooner</td><td>Port Arthur</td><td>1971</td><td>437 ft</td></tr>
      <tr><td>Cormorant 100</td><td>Trawler</td><td>Mobile</td><td>1984</td><td>474 ft</td></tr>
      <tr><td>Dauntless 100</td><td>Ferry</td><td>New Orleans</td><td>1997</td><td>511 ft</td></tr>
      <tr><td>Ember 100</td><td>Tug</td><td>Galveston</td><td>2010</td><td>548 ft</td></tr>
      <tr><td>Fathom 100</td><td>Ketch</td><td>Pensacola</td><td>2023</td><td>585 ft</td></tr>
      <tr><td>Gale 100</td><td>Container ship</td><td>Biloxi</td><td>1970</td><td>622 ft</td></tr>
      <tr><td>Halyard 100</td><td>Pilot boat</td><td>Corpus Christi</td><td>1983</td><td>659 ft</td></tr>
      <tr><td>Ironside 100</td><td>Barge</td><td>Tampa</td><td>1996</td><td>696 ft</td></tr>
      <tr><td>Juniper 100</td><td>Schooner</td><td>Port Arthur</td><td>2009</td><td>733 ft</td></tr>
      <tr><td>Kestrel 100</td><td>Trawler</td><td>Mobile</td><td>2022</td><td>770 ft</td></tr>
      <tr><td>Lodestar 100</td><td>Ferry</td><td>New Orleans</td><td>1969</td><td>807 ft</td></tr>
      <tr><td>Mistral 100</td><td>Tug</td><td>Galveston</td><td>1982</td><td>844 ft</td></tr>
      <tr><td>Nautilus 100</td><td>Ketch</td><td>Pensacola</td><td>1995</td><td>881 ft</td></tr>
      <tr><td>Osprey 100</td><td>Container ship</td><td>Biloxi</td><td>2008</td><td>918 ft</td></tr>
      <tr><td>Pelican 100</td><td>Pilot boat</td><td>Corpus Christi</td><td>2021</td><td>55 ft</td></tr>
      <tr><td>Quarterdeck 100</td><td>Barge</td><td>Tampa</td><td>1968</td><td>92 ft</td></tr>
      <tr><td>Riptide 100</td><td>Schooner</td><td>Port Arthur</td><td>1981</td><td>129 ft</td></tr>
      <tr><td>Sextant 100</td><td>Trawler</td><td>Mobile</td><td>1994</td><td>166 ft</td></tr>
      <tr><td>Tern 100</td><td>Ferry</td><td>New Orleans</td><td>2007</td><td>203 ft</td></tr>
      <tr><td>Albatross 101</td><td>Tug</td><td>Galveston</td><td>2020</td><td>240 ft</td></tr>
      <tr><td>Bluefin 101</td><td>Ketch</td><td>Pensacola</td><td>1967</td><td>277 ft</td></tr>
      <tr><td>Cormorant 101</td><td>Container ship</td><td>Biloxi</td><td>1980</td><td>314 ft</td></tr>
      <tr><td>Dauntless 101</td><td>Pilot boat</td><td>Corpus Christi</td><td>1993</td><td>351 ft</td></tr>
      <tr><td>Ember 101</td><td>Barge</td><td>Tampa</td><td>2006</td><td>388 ft</td></tr>
      <tr><td>Fathom 101</td><td>Schooner</td><td>Port Arthur</td><td>2019</td><td>425 ft</td></tr>
      <tr><td>Gale 101</td><td>Trawler</td><td>Mobile</td><td>1966</td><td>462 ft</td></tr>
      <tr><td>Halyard 101</td><td>Ferry</td><td>New Orleans</td><td>1979</td><td>499 ft</td></tr>
      <tr><td>Ironside 101</td><td>Tug</td><td>Galveston</td><td>1992</td><td>536 ft</td></tr>
      <tr><td>Juniper 101</td><td>Ketch</td><td>Pensacola</td><td>2005</td><td>573 ft</td></tr>
      <tr><td>Kestrel 101</td><td>Container ship</td><td>Biloxi</td><td>2018</td><td>610 ft</td></tr>
      <tr><td>Lodestar 101</td><td>Pilot boat</td><td>Corpus Christi</td><td>1965</td><td>647 ft</td></tr>
      <tr><td>Mistral 101</td><td>Barge</td><td>Tampa</td><td>1978</td><td>684 ft</td></tr>
      <tr><td>Nautilus 101</td><td>Schooner</td><td>Port Arthur</td><td>1991</td><td>721 ft</td></tr>
      <tr><td>Osprey 101</td><td>Trawler</td><td>Mobile</td><td>2004</td><td>758 ft</td></tr>
      <tr><td>Pelican 101</td><td>Ferry</td><td>New Orleans</td><td>2017</td><td>795 ft</td></tr>
      <tr><td>Quarterdeck 101</td><td>Tug</td><td>Galveston</td><td>1964</td><td>832 ft</td></tr>
      <tr><td>Riptide 101</td><td>Ketch</td><td>Pensacola</td><td>1977</td><td>869 ft</td></tr>
      <tr><td>Sextant 101</td><td>Container ship</td><td>Biloxi</td><td>1990</td><td>906 ft</td></tr>
      <tr><td>Tern 101</td><td>Pilot boat</td><td>Corpus Christi</td><td>2003</td><td>43 ft</td></tr>
      <tr><td>Albatross 102</td><td>Barge</td><td>Tampa</td><td>2016</td><td>80 ft</td></tr>
      <tr><td>Bluefin 102</td><td>Schooner</td><td>Port Arthur</td><td>1963</td><td>117 ft</td></tr>
      <tr><td>Cormorant 102</td><td>Trawler</td><td>Mobile</td><td>1976</td><td>154 ft</td></tr>
      <tr><td>Dauntless 102</td><td>Ferry</td><td>New Orleans</td><td>1989</td><td>191 ft</td></tr>
      <tr><td>Ember 102</td><td>Tug</td><td>Galveston</td><td>2002</td><td>228 ft</td></tr>
      <tr><td>Fathom 102</td><td>Ketch</td><td>Pensacola</td><td>2015</td><td>265 ft</td></tr>
      <tr><td>Gale 102</td><td>Container ship</td><td>Biloxi</td><td>1962</td><td>302 ft</td></tr>
      <tr><td>Halyard 102</td><td>Pilot boat</td><td>Corpus Christi</td><td>1975</td><td>339 ft</td></tr>
      <tr><td>Ironside 102</td><td>Barge</td><td>Tampa</td><td>1988</td><td>376 ft</td></tr>
      <tr><td>Juniper 102</td><td>Schooner</td><td>Port Arthur</td><td>2001</td><td>413 ft</td></tr>
      <tr><td>Kestrel 102</td><td>Trawler</td><td>Mobile</td><td>2014</td><td>450 ft</td></tr>
      <tr><td>Lodestar 102</td><td>Ferry</td><td>New Orleans</td><td>1961</td><td>487 ft</td></tr>
      <tr><td>Mistral 102</td><td>Tug</td><td>Galveston</td><td>1974</td><td>524 ft</td></tr>
      <tr><td>Nautilus 102</td><td>Ketch</td><td>Pensacola</td><td>1987</td><td>561 ft</td></tr>
      <tr><td>Osprey 102</td><td>Container ship</td><td>Biloxi</td><td>2000</td><td>598 ft</td></tr>
      <tr><td>Pelican 102</td><td>Pilot boat</td><td>Corpus Christi</td><td>2013</td><td>635 ft</td></tr>
      <tr><td>Quarterdeck 102</td><td>Barge</td><td>Tampa</td><td>1960</td><td>672 ft</td></tr>
      <tr><td>Riptide 102</td><td>Schooner</td><td>Port Arthur</td><td>1973</td><td>709 ft</td></tr>
      <tr><td>Sextant 102</td><td>Trawler</td><td>Mobile</td><td>1986</td><td>746 ft</td></tr>
      <tr><td>Tern 102</td><td>Ferry</td><td>New Orleans</td><td>1999</td><td>783 ft</td></tr>
      <tr><td>Albatross 103</td><td>Tug</td><td>Galveston</td><td>2012</td><td>820 ft</td></tr>
      <tr><td>Bluefin 103</td><td>Ketch</td><td>Pensacola</td><td>1959</td><td>857 ft</td></tr>
      <tr><td>Cormorant 103</td><td>Container ship</td><td>Biloxi</td><td>1972</td><td>894 ft</td></tr>
      <tr><td>Dauntless 103</td><td>Pilot boat</td><td>Corpus Christi</td><td>1985</td><td>931 ft</td></tr>
      <tr><td>Ember 103</td><td>Barge</td><td>Tampa</td><td>1998</td><td>68 ft</td></tr>
      <tr><td>Fathom 103</td><td>Schooner</td><td>Port Arthur</td><td>2011</td><td>105 ft</td></tr>
      <tr><td>Gale 103</td><td>Trawler</td><td>Mobile</td><td>1958</td><td>142 ft</td></tr>
      <tr><td>Halyard 103</td><td>Ferry</td><td>New Orleans</td><td>1971</td><td>179 ft</td></tr>
      <tr><td>Ironside 103</td><td>Tug</td><td>Galveston</td><td>1984</td><td>216 ft</td></tr>
      <tr><td>Juniper 103</td><td>Ketch</td><td>Pensacola</td><td>1997</td><td>253 ft</td></tr>
      <tr><td>Kestrel 103</td><td>Container ship</td><td>Biloxi</td><td>2010</td><td>290 ft</td></tr>
      <tr><td>Lodestar 103</td><td>Pilot boat</td><td>Corpus Christi</td><td>2023</td><td>327 ft</td></tr>
      <tr><td>Mistral 103</td><td>Barge</td><td>Tampa</td><td>1970</td><td>364 ft</td></tr>
      <tr><td>Nautilus 103</td><td>Schooner</td><td>Port Arthur</td><td>1983</td><td>401 ft</td></tr>
      <tr><td>Osprey 103</td><td>Trawler</td><td>Mobile</td><td>1996</td><td>438 ft</td></tr>
      <tr><td>Pelican 103</td><td>Ferry</td><td>New Orleans</td><td>2009</td><td>475 ft</td></tr>
      <tr><td>Quarterdeck 103</td><td>Tug</td><td>Galveston</td><td>2022</td><td>512 ft</td></tr>
      <tr><td>Riptide 103</td><td>Ketch</td><td>Pensacola</td><td>1969</td><td>549 ft</td></tr>
      <tr><td>Sextant 103</td><td>Container ship</td><td>Biloxi</td><td>1982</td><td>586 ft</td></tr>
      <tr><td>Tern 103</td><td>Pilot boat</td><td>Corpus Christi</td><td>1995</td><td>623 ft</td></tr>
      <tr><td>Albatross 104</td><td>Barge</td><td>Tampa</td><td>2008</td><td>660 ft</td></tr>
      <tr><td>Bluefin 104</td><td>Schooner</td><td>Port Arthur</td><td>2021</td><td>697 ft</td></tr>
      <tr><td>Cormorant 104</td><td>Trawler</td><td>Mobile</td><td>1968</td><td>734 ft</td></tr>
      <tr><td>Dauntless 104</td><td>Ferry</td><td>New Orleans</td><td>1981</td><td>771 ft</td></tr>
      <tr><td>Ember 104</td><td>Tug</td><td>Galveston</td><td>1994</td><td>808 ft</td></tr>
      <tr><td>Fathom 104</td><td>Ketch</td><td>Pensacola</td><td>2007</td><td>845 ft</td></tr>
      <tr><td>Gale 104</td><td>Container ship</td><td>Biloxi</td><td>2020</td><td>882 ft</td></tr>
      <tr><td>Halyard 104</td><td>Pilot boat</td><td>Corpus Christi</td><td>1967</td><td>919 ft</td></tr>
      <tr><td>Ironside 104</td><td>Barge</td><td>Tampa</td><td>1980</td><td>56 ft</td></tr>
      <tr><td>Juniper 104</td><td>Schooner</td><td>Port Arthur</td><td>1993</td><td>93 ft</td></tr>
      <tr><td>Kestrel 104</td><td>Trawler</td><td>Mobile</td><td>2006</td><td>130 ft</td></tr>
      <tr><td>Lodestar 104</td><td>Ferry</td><td>New Orleans</td><td>2019</td><td>167 ft</td></tr>
      <tr><td>Mistral 104</td><td>Tug</td><td>Galveston</td><td>1966</td><td>204 ft</td></tr>
      <tr><td>Nautilus 104</td><td>Ketch</td><td>Pensacola</td><td>1979</td><td>241 ft</td></tr>
      <tr><td>Osprey 104</td><td>Container ship</td><td>Biloxi</td><td>1992</td><td>278 ft</td></tr>
      <tr><td>Pelican 104</td><td>Pilot boat</td><td>Corpus Christi</td><td>2005</td><td>315 ft</td></tr>
      <tr><td>Quarterdeck 104</td><td>Barge</td><td>Tampa</td><td>2018</td><td>352 ft</td></tr>
      <tr><td>Riptide 104</td><td>Schooner</td><td>Port Arthur</td><td>1965</td><td>389 ft</td></tr>
      <tr><td>Sextant 104</td><td>Trawler</td><td>Mobile</td><td>1978</td><td>426 ft</td></tr>
      <tr><td>Tern 104</td><td>Ferry</td><td>New Orleans</td><td>1991</td><td>463 ft</td></tr>
      <tr><td>Albatross 105</td><td>Tug</td><td>Galveston</td><td>2004</td><td>500 ft</td></tr>
      <tr><td>Bluefin 105</td><td>Ketch</td><td>Pensacola</td><td>2017</td><td>537 ft</td></tr>
      <tr><td>Cormorant 105</td><td>Container ship</td><td>Biloxi</td><td>1964</td><td>574 ft</td></tr>
      <tr><td>Dauntless 105</td><td>Pilot boat</td><td>Corpus Christi</td><td>1977</td><td>611 ft</td></tr>
      <tr><td>Ember 105</td><td>Barge</td><td>Tampa</td><td>1990</td><td>648 ft</td></tr>
      <tr><td>Fathom 105</td><td>Schooner</td><td>Port Arthur</td><td>2003</td><td>685 ft</td></tr>
      <tr><td>Gale 105</td><td>Trawler</td><td>Mobile</td><td>2016</td><td>722 ft</td></tr>
      <tr><td>Halyard 105</td><td>Ferry</td><td>New Orleans</td><td>1963</td><td>759 ft</td></tr>
      <tr><td>Ironside 105</td><td>Tug</td><td>Galveston</td><td>1976</td><td>796 ft</td></tr>
      <tr><td>Juniper 105</td><td>Ketch</td><td>Pensacola</td><td>1989</td><td>833 ft</td></tr>
      <tr><td>Kestrel 105</td><td>Container ship</td><td>Biloxi</td><td>2002</td><td>870 ft</td></tr>
      <tr><td>Lodestar 105</td><td>Pilot boat</td><td>Corpus Christi</td><td>2015</td><td>907 ft</td></tr>
      <tr><td>Mistral 105</td><td>Barge</td><td>Tampa</td><td>1962</td><td>44 ft</td></tr>
      <tr><td>Nautilus 105</td><td>Schooner</td><td>Port Arthur</td><td>1975</td><td>81 ft</td></tr>
      <tr><td>Osprey 105</td><td>Trawler</td><td>Mobile</td><td>1988</td><td>118 ft</td></tr>
      <tr><td>Pelican 105</td><td>Ferry</td><td>New Orleans</td><td>2001</td><td>155 ft</td></tr>
      <tr><td>Quarterdeck 105</td><td>Tug</td><td>Galveston</td><td>2014</td><td>192 ft</td></tr>
      <tr><td>Riptide 105</td><td>Ketch</td><td>Pensacola</td><td>1961</td><td>229 ft</td></tr>
      <tr><td>Sextant 105</td><td>Container ship</td><td>Biloxi</td><td>1974</td><td>266 ft</td></tr>
      <tr><td>Tern 105</td><td>Pilot boat</td><td>Corpus Christi</td><td>1987</td><td>303 ft</td></tr>
      <tr><td>Albatross 106</td><td>Barge</td><td>Tampa</td><td>2000</td><td>340 ft</td></tr>
      <tr><td>Bluefin 106</td><td>Schooner</td><td>Port Arthur</td><td>2013</td><td>377 ft</td></tr>
      <tr><td>Cormorant 106</td><td>Trawler</td><td>Mobile</td><td>1960</td><td>414 ft</td></tr>
      <tr><td>Dauntless 106</td><td>Ferry</td><td>New Orleans</td><td>1973</td><td>451 ft</td></tr>
      <tr><td>Ember 106</td><td>Tug</td><td>Galveston</td><td>1986</td><td>488 ft</td></tr>
      <tr><td>Fathom 106</td><td>Ketch</td><td>Pensacola</td><td>1999</td><td>525 ft</td></tr>
      <tr><td>Gale 106</td><td>Container ship</td><td>Biloxi</td><td>2012</td><td>562 ft</td></tr>
      <tr><td>Halyard 106</td><td>Pilot boat</td><td>Corpus Christi</td><td>1959</td><td>599 ft</td></tr>
      <tr><td>Ironside 106</td><td>Barge</td><td>Tampa</td><td>1972</td><td>636 ft</td></tr>
      <tr><td>Juniper 106</td><td>Schooner</td><td>Port Arthur</td><td>1985</td><td>673 ft</td></tr>
      <tr><td>Kestrel 106</td><td>Trawler</td><td>Mobile</td><td>1998</td><td>710 ft</td></tr>
      <tr><td>Lodestar 106</td><td>Ferry</td><td>New Orleans</td><td>2011</td><td>747 ft</td></tr>
      <tr><td>Mistral 106</td><td>Tug</td><td>Galveston</td><td>1958</td><td>784 ft</td></tr>
      <tr><td>Nautilus 106</td><td>Ketch</td><td>Pensacola</td><td>1971</td><td>821 ft</td></tr>
      <tr><td>Osprey 106</td><td>Container ship</td><td>Biloxi</td><td>1984</td><td>858 ft</td></tr>
      <tr><td>Pelican 106</td><td>Pilot boat</td><td>Corpus Christi</td><td>1997</td><td>895 ft</td></tr>
      <tr><td>Quarterdeck 106</td><td>Barge</td><td>Tampa</td><td>2010</td><td>932 ft</td></tr>
      <tr><td>Riptide 106</td><td>Schooner</td><td>Port Arthur</td><td>2023</td><td>69 ft</td></tr>
      <tr><td>Sextant 106</td><td>Trawler</td><td>Mobile</td><td>1970</td><td>106 ft</td></tr>
      <tr><td>Tern 106</td><td>Ferry</td><td>New Orleans</td><td>1983</td><td>143 ft</td></tr>
      <tr><td>Albatross 107</td><td>Tug</td><td>Galveston</td><td>1996</td><td>180 ft</td></tr>
      <tr><td>Bluefin 107</td><td>Ketch</td><td>Pensacola</td><td>2009</td><td>217 ft</td></tr>
      <tr><td>Cormorant 107</td><td>Container ship</td><td>Biloxi</td><td>2022</td><td>254 ft</td></tr>
      <tr><td>Dauntless 107</td><td>Pilot boat</td><td>Corpus Christi</td><td>1969</td><td>291 ft</td></tr>
      <tr><td>Ember 107</td><td>Barge</td><td>Tampa</td><td>1982</td><td>328 ft</td></tr>
      <tr><td>Fathom 107</td><td>Schooner</td><td>Port Arthur</td><td>1995</td><td>365 ft</td></tr>
      <tr><td>Gale 107</td><td>Trawler</td><td>Mobile</td><td>2008</td><td>402 ft</td></tr>
      <tr><td>Halyard 107</td><td>Ferry</td><td>New Orleans</td><td>2021</td><td>439 ft</td></tr>
      <tr><td>Ironside 107</td><td>Tug</td><td>Galveston</td><td>1968</td><td>476 ft</td></tr>
      <tr><td>Juniper 107</td><td>Ketch</td><td>Pensacola</td><td>1981</td><td>513 ft</td></tr>
      <tr><td>Kestrel 107</td><td>Container ship</td><td>Biloxi</td><td>1994</td><td>550 ft</td></tr>
      <tr><td>Lodestar 107</td><td>Pilot boat</td><td>Corpus Christi</td><td>2007</td><td>587 ft</td></tr>
      <tr><td>Mistral 107</td><td>Barge</td><td>Tampa</td><td>2020</td><td>624 ft</td></tr>
      <tr><td>Nautilus 107</td><td>Schooner</td><td>Port Arthur</td><td>1967</td><td>661 ft</td></tr>
      <tr><td>Osprey 107</td><td>Trawler</td><td>Mobile</td><td>1980</td><td>698 ft</td></tr>
      <tr><td>Pelican 107</td><td>Ferry</td><td>New Orleans</td><td>1993</td><td>735 ft</td></tr>
      <tr><td>Quarterdeck 107</td><td>Tug</td><td>Galveston</td><td>2006</td><td>772 ft</td></tr>
      <tr><td>Riptide 107</td><td>Ketch</td><td>Pensacola</td><td>2019</td><td>809 ft</td></tr>
      <tr><td>Sextant 107</td><td>Container ship</td><td>Biloxi</td><td>1966</td><td>846 ft</td></tr>
      <tr><td>Tern 107</td><td>Pilot boat</td><td>Corpus Christi</td><td>1979</td><td>883 ft</td></tr>
      <tr><td>Albatross 108</td><td>Barge</td><td>Tampa</td><td>1992</td><td>920 ft</td></tr>
      <tr><td>Bluefin 108</td><td>Schooner</td><td>Port Arthur</td><td>2005</td><td>57 ft</td></tr>
      <tr><td>Cormorant 108</td><td>Trawler</td><td>Mobile</td><td>2018</td><td>94 ft</td></tr>
      <tr><td>Dauntless 108</td><td>Ferry</td><td>New Orleans</td><td>1965</td><td>131 ft</td></tr>
      <tr><td>Ember 108</td><td>Tug</td><td>Galveston</td><td>1978</td><td>168 ft</td></tr>
      <tr><td>Fathom 108</td><td>Ketch</td><td>Pensacola</td><td>1991</td><td>205 ft</td></tr>
      <tr><td>Gale 108</td><td>Container ship</td><td>Biloxi</td><td>2004</td><td>242 ft</td></tr>
      <tr><td>Halyard 108</td><td>Pilot boat</td><td>Corpus Christi</td><td>2017</td><td>279 ft</td></tr>
      <tr><td>Ironside 108</td><td>Barge</td><td>Tampa</td><td>1964</td><td>316 ft</td></tr>
      <tr><td>Juniper 108</td><td>Schooner</td><td>Port Arthur</td><td>1977</td><td>353 ft</td></tr>
    </tbody>
  </table>
</div>
</main>
<script>
const tb = document.querySelector(''#t tbody'');
document.getElementById(''f'').oninput = (e) => { const v = e.target.value.toLowerCase(); [...tb.rows].forEach((r) => r.style.display = r.textContent.toLowerCase().includes(v) ? '''' : ''none''); };
let dir = 1;
document.querySelectorAll(''th'').forEach((th) => th.onclick = () => {
  const k = +th.dataset.k; dir = -dir;
  [...tb.rows].sort((a, b) => a.cells[k].textContent.localeCompare(b.cells[k].textContent, undefined, { numeric: true }) * dir).forEach((r) => tb.append(r));
});
</script>
</body>
</html>
', 'public', '2026-11-28T12:51:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('0c097b61-2b65-5329-a85c-8a704bb2b450', 'b224f19c-8c21-5760-81ac-1d47cfc1f50d', '433a9562-7e5c-5c9b-9578-db5eb90cbdd3', '95dd3648-e523-58a1-8d36-4caa8c66069a', 'Search box across every column', true, true, '2026-11-28T12:19:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('408ec285-c6d4-58f2-87a7-d387b469688e', '0c097b61-2b65-5329-a85c-8a704bb2b450', '95dd3648-e523-58a1-8d36-4caa8c66069a', '9ae68257-0826-5d18-8ef5-bcecb81121ab', 'b224f19c-8c21-5760-81ac-1d47cfc1f50d', '2026-11-28T12:20:00+00:00', true, 'a794e2d5-f57d-52af-94dc-1a871059bcb1', '2026-11-28T12:20:00+00:00');
insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ('433a9562-7e5c-5c9b-9578-db5eb90cbdd3', 'a794e2d5-f57d-52af-94dc-1a871059bcb1', 'This reply missed the keyboard part', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-28T12:22:00+00:00');
insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ('433a9562-7e5c-5c9b-9578-db5eb90cbdd3', 'published', 'Every vessel on the Gulf, searchable and sortable.', '2026-11-28T13:05:00+00:00', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-28T13:05:00+00:00', '2026-11-28T13:05:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('7340c669-5751-5c72-beed-94ebf66f8bd3', 'Habits that stick', 'A four-week habit grid.', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', 'public', '924f1e09-6919-5a3d-b669-c5075e0d4d4f', 'open', '2026-11-24T11:00:00+00:00', '2026-11-24T14:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('7340c669-5751-5c72-beed-94ebf66f8bd3', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', 'owner', '2026-11-24T11:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('7340c669-5751-5c72-beed-94ebf66f8bd3', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'crew', '2026-11-24T11:05:00+00:00', true);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('4781292b-c967-57cd-acad-0e1f1d43d266', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', 'Habits that stick', 'public', false, '2026-11-24T11:00:00+00:00', '2026-11-24T11:22:00+00:00', '2026-11-24T11:22:00+00:00', 'claude-opus-5-5', 85, 'keystrokes', 2, '7340c669-5751-5c72-beed-94ebf66f8bd3');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('cd945b2b-a33c-581d-bc96-f033d5050568', '4781292b-c967-57cd-acad-0e1f1d43d266', 1, 'A habit tracker grid: five habits, 28 days', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-24T11:02:00+00:00', '2026-11-24T11:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('389f37b6-e67b-5bae-a9f9-d3d7fb5f0625', '4781292b-c967-57cd-acad-0e1f1d43d266', 2, 'Click a square to toggle it', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-24T11:11:00+00:00', '2026-11-24T11:12:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('10363223-ed0d-5d96-b94b-471c5ff384a2', '5f00da3e-80f4-50d5-91ae-e14defa871bd', 'Habits that stick', 'public', false, '2026-11-24T11:28:00+00:00', '2026-11-24T11:50:00+00:00', '2026-11-24T11:50:00+00:00', 'claude-opus-5-5', 73, 'keystrokes', 2, '7340c669-5751-5c72-beed-94ebf66f8bd3');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('f66c2355-b837-5f33-806c-7668141ec1fb', '10363223-ed0d-5d96-b94b-471c5ff384a2', 1, 'Show the current streak with a fire emoji', 'Changed it; the rest is untouched.', 'claude-opus-5-5', 'done', '2026-11-24T11:30:00+00:00', '2026-11-24T11:31:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('8d2ac210-7c74-5eb1-ba88-9b6205804f5f', '10363223-ed0d-5d96-b94b-471c5ff384a2', 2, 'Make the squares rounded and green', 'Updated. Let me know if you want it tighter.', 'claude-opus-5-5', 'done', '2026-11-24T11:39:00+00:00', '2026-11-24T11:40:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('f80b240a-69d4-5985-b47e-da3d853723ad', '10363223-ed0d-5d96-b94b-471c5ff384a2', 'habits.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Habit Grid</title>
<style>
  :root { --accent: #16a34a; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .hrow { display: grid; grid-template-columns: 170px 60px 1fr; align-items: center; gap: 10px; padding: 8px 0; border-bottom: 1px solid #f0f3f5; }
  .name { font-weight: 600; } .streak { color: var(--mute); font-size: 14px; }
  .cells { display: grid; grid-template-columns: repeat(28, 1fr); gap: 3px; }
  .cell { padding: 0; height: 18px; border-radius: 4px; background: #e8edf1; }
  .cell.on { background: var(--accent); }
</style>
</head>
<body>
<main>
<h1>Habit Grid</h1><p class="sub">Four weeks at a glance. Click a square to mark the day.</p><div class="card" id="g"></div>
</main>
<script>
const H = ["Walk 8k steps", "Read 20 pages", "No phone after 10", "Write 300 words", "Stretch"];
const grid = document.getElementById(''g''), days = 28;
const done = H.map(() => Array.from({ length: days }, () => Math.random() < .55));
function render() {
  grid.innerHTML = '''';
  H.forEach((h, i) => {
    const row = document.createElement(''div''); row.className = ''hrow'';
    const streak = (() => { let s = 0; for (let d = days - 1; d >= 0 && done[i][d]; d--) s++; return s; })();
    row.innerHTML = `<span class="name">${h}</span><span class="streak">🔥 ${streak}</span>`;
    const cells = document.createElement(''div''); cells.className = ''cells'';
    done[i].forEach((on, d) => {
      const c = document.createElement(''button''); c.className = ''cell'' + (on ? '' on'' : ''''); c.title = ''Day '' + (d + 1);
      c.onclick = () => { done[i][d] = !done[i][d]; render(); };
      cells.append(c);
    });
    row.append(cells); grid.append(row);
  });
}
render();
</script>
</body>
</html>
', 2716, 5, 2, '2026-11-24T11:40:00+00:00', '2026-11-24T11:40:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('4f8c29f2-5f69-5a5e-b03f-b4fff1a854ed', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '10363223-ed0d-5d96-b94b-471c5ff384a2', 'Habit Grid', 'file', 'habits.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Habit Grid</title>
<style>
  :root { --accent: #16a34a; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  .hrow { display: grid; grid-template-columns: 170px 60px 1fr; align-items: center; gap: 10px; padding: 8px 0; border-bottom: 1px solid #f0f3f5; }
  .name { font-weight: 600; } .streak { color: var(--mute); font-size: 14px; }
  .cells { display: grid; grid-template-columns: repeat(28, 1fr); gap: 3px; }
  .cell { padding: 0; height: 18px; border-radius: 4px; background: #e8edf1; }
  .cell.on { background: var(--accent); }
</style>
</head>
<body>
<main>
<h1>Habit Grid</h1><p class="sub">Four weeks at a glance. Click a square to mark the day.</p><div class="card" id="g"></div>
</main>
<script>
const H = ["Walk 8k steps", "Read 20 pages", "No phone after 10", "Write 300 words", "Stretch"];
const grid = document.getElementById(''g''), days = 28;
const done = H.map(() => Array.from({ length: days }, () => Math.random() < .55));
function render() {
  grid.innerHTML = '''';
  H.forEach((h, i) => {
    const row = document.createElement(''div''); row.className = ''hrow'';
    const streak = (() => { let s = 0; for (let d = days - 1; d >= 0 && done[i][d]; d--) s++; return s; })();
    row.innerHTML = `<span class="name">${h}</span><span class="streak">🔥 ${streak}</span>`;
    const cells = document.createElement(''div''); cells.className = ''cells'';
    done[i].forEach((on, d) => {
      const c = document.createElement(''button''); c.className = ''cell'' + (on ? '' on'' : ''''); c.title = ''Day '' + (d + 1);
      c.onclick = () => { done[i][d] = !done[i][d]; render(); };
      cells.append(c);
    });
    row.append(cells); grid.append(row);
  });
}
render();
</script>
</body>
</html>
', 'public', '2026-11-24T11:42:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('95dfbb0c-9610-5ced-b3f5-f4c45a56b15a', '10363223-ed0d-5d96-b94b-471c5ff384a2', '7340c669-5751-5c72-beed-94ebf66f8bd3', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', 'Show the current streak with a fire emoji', true, true, '2026-11-24T11:29:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('a297529b-8b14-50b3-8533-0d9eb21eedd7', '95dfbb0c-9610-5ced-b3f5-f4c45a56b15a', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '10363223-ed0d-5d96-b94b-471c5ff384a2', '2026-11-24T11:30:00+00:00', true, 'f66c2355-b837-5f33-806c-7668141ec1fb', '2026-11-24T11:30:00+00:00');
insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ('7340c669-5751-5c72-beed-94ebf66f8bd3', 'published', 'A four-week habit grid.', '2026-11-24T11:56:00+00:00', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-11-24T11:56:00+00:00', '2026-11-24T11:56:00+00:00');
insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ('e47e2201-4e3e-5586-8d94-c6a4cb293c65', 'Harbor almanac', 'Tides for three years, for the sales demo.', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', 'public', '50404c5c-c4e9-5902-8b06-0c61a43b519c', 'open', '2026-11-30T15:00:00+00:00', '2026-11-30T18:00:00+00:00');
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('e47e2201-4e3e-5586-8d94-c6a4cb293c65', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', 'owner', '2026-11-30T15:00:00+00:00', false);
insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ('e47e2201-4e3e-5586-8d94-c6a4cb293c65', '9ae68257-0826-5d18-8ef5-bcecb81121ab', 'crew', '2026-11-30T15:05:00+00:00', true);
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('6c783bc9-50d8-5b0b-aae2-0864375e342c', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', 'Harbor almanac', 'public', false, '2026-11-30T15:00:00+00:00', '2026-11-30T15:22:00+00:00', '2026-11-30T15:22:00+00:00', 'claude-opus-5-5', 51, 'keystrokes', 2, 'e47e2201-4e3e-5586-8d94-c6a4cb293c65');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('382877dd-bc70-503b-b16a-9084f670e854', '6c783bc9-50d8-5b0b-aae2-0864375e342c', 1, 'Reuse Theo’s tide table but for three years', 'Changed it; the rest is untouched.', 'claude-opus-5-5', 'done', '2026-11-30T15:02:00+00:00', '2026-11-30T15:03:20+00:00');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('7e55cab4-288a-5455-bf62-215a8a68c911', '6c783bc9-50d8-5b0b-aae2-0864375e342c', 2, 'Purple header for the demo', 'Done. I built it as one HTML file with the styles and script inline.', 'claude-opus-5-5', 'done', '2026-11-30T15:11:00+00:00', '2026-11-30T15:12:20+00:00');
insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ('1177d58f-d30a-5cd2-bc4a-2e50f5b98eb6', '9ae68257-0826-5d18-8ef5-bcecb81121ab', 'Harbor almanac', 'public', false, '2026-11-30T15:28:00+00:00', '2026-11-30T15:41:00+00:00', '2026-11-30T15:41:00+00:00', 'claude-opus-5-5', 71, 'keystrokes', 1, 'e47e2201-4e3e-5586-8d94-c6a4cb293c65');
insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ('17b174a9-45e4-53a7-bcc3-20427f7b463c', '1177d58f-d30a-5cd2-bc4a-2e50f5b98eb6', 1, 'Rename it Harbor Almanac', 'Here it is, with keyboard support too.', 'claude-opus-5-5', 'done', '2026-11-30T15:30:00+00:00', '2026-11-30T15:31:20+00:00');
insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ('12c68d33-0d57-5336-922e-2828235a4120', '1177d58f-d30a-5cd2-bc4a-2e50f5b98eb6', 'almanac.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Harbor Almanac</title>
<style>
  :root { --accent: #9333ea; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  table { width: 100%; border-collapse: collapse; font-variant-numeric: tabular-nums; }
  th, td { padding: 8px 14px; text-align: left; border-bottom: 1px solid #edf1f4; }
  thead th { position: sticky; top: 0; background: var(--accent); color: #fff; }
  tbody tr:nth-child(even) { background: #f8fafb; }
</style>
</head>
<body>
<main>
<h1>Harbor Almanac</h1>
<p class="sub">High and low water for the coming year. Type to filter by date.</p>
<input id="f" placeholder="Filter, e.g. Mar or Sat" style="margin-bottom:16px">
<div class="card" style="padding:0;overflow:hidden">
  <table id="t">
    <thead><tr><th>Day</th><th>High</th><th>Height</th><th>Low</th><th>Height</th><th>Moon</th></tr></thead>
    <tbody>
      <tr><td>Fri Jan 01</td><td>00:00</td><td>4.6 ft</td><td>06:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Sat Jan 02</td><td>00:50</td><td>4.5 ft</td><td>07:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 03</td><td>01:40</td><td>4.3 ft</td><td>07:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Jan 04</td><td>02:30</td><td>4.0 ft</td><td>08:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Jan 05</td><td>03:20</td><td>3.6 ft</td><td>09:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Jan 06</td><td>04:10</td><td>3.2 ft</td><td>10:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Jan 07</td><td>05:00</td><td>3.0 ft</td><td>11:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jan 08</td><td>05:50</td><td>2.8 ft</td><td>12:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 09</td><td>06:40</td><td>2.8 ft</td><td>12:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jan 10</td><td>07:30</td><td>3.0 ft</td><td>13:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 11</td><td>08:20</td><td>3.3 ft</td><td>14:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Jan 12</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Jan 13</td><td>10:00</td><td>4.0 ft</td><td>16:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Jan 14</td><td>10:50</td><td>4.4 ft</td><td>17:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 15</td><td>11:40</td><td>4.6 ft</td><td>17:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Sat Jan 16</td><td>12:30</td><td>4.6 ft</td><td>18:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 17</td><td>13:20</td><td>4.5 ft</td><td>19:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jan 18</td><td>14:10</td><td>4.2 ft</td><td>20:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jan 19</td><td>15:00</td><td>3.9 ft</td><td>21:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Jan 20</td><td>15:50</td><td>3.5 ft</td><td>22:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jan 21</td><td>16:40</td><td>3.2 ft</td><td>22:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jan 22</td><td>17:30</td><td>2.9 ft</td><td>23:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jan 23</td><td>18:20</td><td>2.8 ft</td><td>00:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jan 24</td><td>19:10</td><td>2.9 ft</td><td>01:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 25</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jan 26</td><td>20:50</td><td>3.4 ft</td><td>03:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jan 27</td><td>21:40</td><td>3.8 ft</td><td>03:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jan 28</td><td>22:30</td><td>4.1 ft</td><td>04:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jan 29</td><td>23:20</td><td>4.4 ft</td><td>05:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 30</td><td>00:10</td><td>4.6 ft</td><td>06:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 31</td><td>01:00</td><td>4.6 ft</td><td>07:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Mon Feb 01</td><td>01:50</td><td>4.4 ft</td><td>08:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Feb 02</td><td>02:40</td><td>4.2 ft</td><td>08:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Feb 03</td><td>03:30</td><td>3.8 ft</td><td>09:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Feb 04</td><td>04:20</td><td>3.4 ft</td><td>10:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Feb 05</td><td>05:10</td><td>3.1 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Feb 06</td><td>06:00</td><td>2.9 ft</td><td>12:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Feb 07</td><td>06:50</td><td>2.8 ft</td><td>13:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 08</td><td>07:40</td><td>2.9 ft</td><td>13:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Feb 09</td><td>08:30</td><td>3.1 ft</td><td>14:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Feb 10</td><td>09:20</td><td>3.5 ft</td><td>15:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Feb 11</td><td>10:10</td><td>3.8 ft</td><td>16:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Feb 12</td><td>11:00</td><td>4.2 ft</td><td>17:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Feb 13</td><td>11:50</td><td>4.5 ft</td><td>18:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Feb 14</td><td>12:40</td><td>4.6 ft</td><td>18:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Mon Feb 15</td><td>13:30</td><td>4.6 ft</td><td>19:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Feb 16</td><td>14:20</td><td>4.4 ft</td><td>20:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Feb 17</td><td>15:10</td><td>4.1 ft</td><td>21:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Feb 18</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Feb 19</td><td>16:50</td><td>3.3 ft</td><td>23:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Feb 20</td><td>17:40</td><td>3.0 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Feb 21</td><td>18:30</td><td>2.8 ft</td><td>00:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 22</td><td>19:20</td><td>2.8 ft</td><td>01:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Feb 23</td><td>20:10</td><td>2.9 ft</td><td>02:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Feb 24</td><td>21:00</td><td>3.2 ft</td><td>03:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Feb 25</td><td>21:50</td><td>3.6 ft</td><td>04:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Feb 26</td><td>22:40</td><td>3.9 ft</td><td>04:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Feb 27</td><td>23:30</td><td>4.3 ft</td><td>05:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Feb 28</td><td>00:20</td><td>4.5 ft</td><td>06:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Mar 01</td><td>01:10</td><td>4.6 ft</td><td>07:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 02</td><td>02:00</td><td>4.5 ft</td><td>08:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Wed Mar 03</td><td>02:50</td><td>4.3 ft</td><td>09:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Mar 04</td><td>03:40</td><td>4.0 ft</td><td>09:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Mar 05</td><td>04:30</td><td>3.6 ft</td><td>10:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Mar 06</td><td>05:20</td><td>3.3 ft</td><td>11:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Mar 07</td><td>06:10</td><td>3.0 ft</td><td>12:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Mar 08</td><td>07:00</td><td>2.8 ft</td><td>13:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 09</td><td>07:50</td><td>2.8 ft</td><td>14:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Mar 10</td><td>08:40</td><td>3.0 ft</td><td>14:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Mar 11</td><td>09:30</td><td>3.3 ft</td><td>15:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Mar 12</td><td>10:20</td><td>3.6 ft</td><td>16:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Mar 13</td><td>11:10</td><td>4.0 ft</td><td>17:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Mar 14</td><td>12:00</td><td>4.3 ft</td><td>18:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Mar 15</td><td>12:50</td><td>4.5 ft</td><td>19:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 16</td><td>13:40</td><td>4.6 ft</td><td>19:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Wed Mar 17</td><td>14:30</td><td>4.5 ft</td><td>20:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 18</td><td>15:20</td><td>4.2 ft</td><td>21:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Mar 19</td><td>16:10</td><td>3.9 ft</td><td>22:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Mar 20</td><td>17:00</td><td>3.5 ft</td><td>23:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Mar 21</td><td>17:50</td><td>3.2 ft</td><td>00:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Mar 22</td><td>18:40</td><td>2.9 ft</td><td>00:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 23</td><td>19:30</td><td>2.8 ft</td><td>01:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Mar 24</td><td>20:20</td><td>2.8 ft</td><td>02:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 25</td><td>21:10</td><td>3.0 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Mar 26</td><td>22:00</td><td>3.4 ft</td><td>04:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Mar 27</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Mar 28</td><td>23:40</td><td>4.1 ft</td><td>05:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Mar 29</td><td>00:30</td><td>4.4 ft</td><td>06:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 30</td><td>01:20</td><td>4.6 ft</td><td>07:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Mar 31</td><td>02:10</td><td>4.6 ft</td><td>08:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 01</td><td>03:00</td><td>4.4 ft</td><td>09:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Fri Apr 02</td><td>03:50</td><td>4.2 ft</td><td>10:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Apr 03</td><td>04:40</td><td>3.8 ft</td><td>10:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Apr 04</td><td>05:30</td><td>3.4 ft</td><td>11:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Apr 05</td><td>06:20</td><td>3.1 ft</td><td>12:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Apr 06</td><td>07:10</td><td>2.9 ft</td><td>13:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Apr 07</td><td>08:00</td><td>2.8 ft</td><td>14:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 08</td><td>08:50</td><td>2.9 ft</td><td>15:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Apr 09</td><td>09:40</td><td>3.1 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Apr 10</td><td>10:30</td><td>3.4 ft</td><td>16:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Apr 11</td><td>11:20</td><td>3.8 ft</td><td>17:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Apr 12</td><td>12:10</td><td>4.2 ft</td><td>18:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Apr 13</td><td>13:00</td><td>4.4 ft</td><td>19:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Apr 14</td><td>13:50</td><td>4.6 ft</td><td>20:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 15</td><td>14:40</td><td>4.6 ft</td><td>20:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Fri Apr 16</td><td>15:30</td><td>4.4 ft</td><td>21:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Apr 17</td><td>16:20</td><td>4.1 ft</td><td>22:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Apr 18</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Apr 19</td><td>18:00</td><td>3.4 ft</td><td>00:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Apr 20</td><td>18:50</td><td>3.0 ft</td><td>01:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Apr 21</td><td>19:40</td><td>2.8 ft</td><td>01:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 22</td><td>20:30</td><td>2.8 ft</td><td>02:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Apr 23</td><td>21:20</td><td>2.9 ft</td><td>03:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Apr 24</td><td>22:10</td><td>3.2 ft</td><td>04:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Apr 25</td><td>23:00</td><td>3.5 ft</td><td>05:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Apr 26</td><td>23:50</td><td>3.9 ft</td><td>06:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Apr 27</td><td>00:40</td><td>4.2 ft</td><td>06:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Apr 28</td><td>01:30</td><td>4.5 ft</td><td>07:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 29</td><td>02:20</td><td>4.6 ft</td><td>08:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Apr 30</td><td>03:10</td><td>4.5 ft</td><td>09:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 01</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Sun May 02</td><td>04:50</td><td>4.0 ft</td><td>11:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon May 03</td><td>05:40</td><td>3.6 ft</td><td>11:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue May 04</td><td>06:30</td><td>3.3 ft</td><td>12:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed May 05</td><td>07:20</td><td>3.0 ft</td><td>13:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu May 06</td><td>08:10</td><td>2.8 ft</td><td>14:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri May 07</td><td>09:00</td><td>2.8 ft</td><td>15:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat May 08</td><td>09:50</td><td>3.0 ft</td><td>16:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun May 09</td><td>10:40</td><td>3.2 ft</td><td>16:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon May 10</td><td>11:30</td><td>3.6 ft</td><td>17:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue May 11</td><td>12:20</td><td>4.0 ft</td><td>18:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed May 12</td><td>13:10</td><td>4.3 ft</td><td>19:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu May 13</td><td>14:00</td><td>4.5 ft</td><td>20:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri May 14</td><td>14:50</td><td>4.6 ft</td><td>21:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 15</td><td>15:40</td><td>4.5 ft</td><td>21:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Sun May 16</td><td>16:30</td><td>4.3 ft</td><td>22:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon May 17</td><td>17:20</td><td>3.9 ft</td><td>23:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue May 18</td><td>18:10</td><td>3.6 ft</td><td>00:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed May 19</td><td>19:00</td><td>3.2 ft</td><td>01:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu May 20</td><td>19:50</td><td>2.9 ft</td><td>02:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri May 21</td><td>20:40</td><td>2.8 ft</td><td>02:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat May 22</td><td>21:30</td><td>2.8 ft</td><td>03:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun May 23</td><td>22:20</td><td>3.0 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon May 24</td><td>23:10</td><td>3.3 ft</td><td>05:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue May 25</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed May 26</td><td>00:50</td><td>4.1 ft</td><td>07:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu May 27</td><td>01:40</td><td>4.4 ft</td><td>07:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri May 28</td><td>02:30</td><td>4.6 ft</td><td>08:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 29</td><td>03:20</td><td>4.6 ft</td><td>09:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun May 30</td><td>04:10</td><td>4.5 ft</td><td>10:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon May 31</td><td>05:00</td><td>4.2 ft</td><td>11:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Tue Jun 01</td><td>05:50</td><td>3.8 ft</td><td>12:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Jun 02</td><td>06:40</td><td>3.5 ft</td><td>12:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jun 03</td><td>07:30</td><td>3.1 ft</td><td>13:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jun 04</td><td>08:20</td><td>2.9 ft</td><td>14:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jun 05</td><td>09:10</td><td>2.8 ft</td><td>15:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 06</td><td>10:00</td><td>2.9 ft</td><td>16:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 07</td><td>10:50</td><td>3.1 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jun 08</td><td>11:40</td><td>3.4 ft</td><td>17:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jun 09</td><td>12:30</td><td>3.8 ft</td><td>18:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jun 10</td><td>13:20</td><td>4.1 ft</td><td>19:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jun 11</td><td>14:10</td><td>4.4 ft</td><td>20:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 12</td><td>15:00</td><td>4.6 ft</td><td>21:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 13</td><td>15:50</td><td>4.6 ft</td><td>22:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 14</td><td>16:40</td><td>4.4 ft</td><td>22:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Tue Jun 15</td><td>17:30</td><td>4.1 ft</td><td>23:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jun 16</td><td>18:20</td><td>3.8 ft</td><td>00:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jun 17</td><td>19:10</td><td>3.4 ft</td><td>01:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Jun 18</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Jun 19</td><td>20:50</td><td>2.9 ft</td><td>03:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 20</td><td>21:40</td><td>2.8 ft</td><td>03:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jun 21</td><td>22:30</td><td>2.9 ft</td><td>04:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 22</td><td>23:20</td><td>3.1 ft</td><td>05:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Jun 23</td><td>00:10</td><td>3.5 ft</td><td>06:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jun 24</td><td>01:00</td><td>3.9 ft</td><td>07:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jun 25</td><td>01:50</td><td>4.2 ft</td><td>08:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Jun 26</td><td>02:40</td><td>4.5 ft</td><td>08:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 27</td><td>03:30</td><td>4.6 ft</td><td>09:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 28</td><td>04:20</td><td>4.6 ft</td><td>10:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 29</td><td>05:10</td><td>4.4 ft</td><td>11:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Jun 30</td><td>06:00</td><td>4.0 ft</td><td>12:12</td><td>0.9 ft</td><td>🌑</td></tr>
      <tr><td>Thu Jul 01</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Jul 02</td><td>07:40</td><td>3.3 ft</td><td>13:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Jul 03</td><td>08:30</td><td>3.0 ft</td><td>14:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 04</td><td>09:20</td><td>2.8 ft</td><td>15:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 05</td><td>10:10</td><td>2.8 ft</td><td>16:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 06</td><td>11:00</td><td>2.9 ft</td><td>17:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 07</td><td>11:50</td><td>3.2 ft</td><td>18:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Jul 08</td><td>12:40</td><td>3.6 ft</td><td>18:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Jul 09</td><td>13:30</td><td>4.0 ft</td><td>19:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Jul 10</td><td>14:20</td><td>4.3 ft</td><td>20:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jul 11</td><td>15:10</td><td>4.5 ft</td><td>21:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 12</td><td>16:00</td><td>4.6 ft</td><td>22:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jul 13</td><td>16:50</td><td>4.5 ft</td><td>23:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 14</td><td>17:40</td><td>4.3 ft</td><td>23:52</td><td>0.8 ft</td><td>🌕</td></tr>
      <tr><td>Thu Jul 15</td><td>18:30</td><td>4.0 ft</td><td>00:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jul 16</td><td>19:20</td><td>3.6 ft</td><td>01:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Jul 17</td><td>20:10</td><td>3.2 ft</td><td>02:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Jul 18</td><td>21:00</td><td>3.0 ft</td><td>03:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 19</td><td>21:50</td><td>2.8 ft</td><td>04:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 20</td><td>22:40</td><td>2.8 ft</td><td>04:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jul 21</td><td>23:30</td><td>3.0 ft</td><td>05:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jul 22</td><td>00:20</td><td>3.3 ft</td><td>06:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Jul 23</td><td>01:10</td><td>3.7 ft</td><td>07:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Jul 24</td><td>02:00</td><td>4.0 ft</td><td>08:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Jul 25</td><td>02:50</td><td>4.4 ft</td><td>09:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 26</td><td>03:40</td><td>4.6 ft</td><td>09:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jul 27</td><td>04:30</td><td>4.6 ft</td><td>10:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 28</td><td>05:20</td><td>4.5 ft</td><td>11:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jul 29</td><td>06:10</td><td>4.2 ft</td><td>12:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Jul 30</td><td>07:00</td><td>3.9 ft</td><td>13:12</td><td>1.0 ft</td><td>🌑</td></tr>
      <tr><td>Sat Jul 31</td><td>07:50</td><td>3.5 ft</td><td>14:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Aug 01</td><td>08:40</td><td>3.2 ft</td><td>14:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Aug 02</td><td>09:30</td><td>2.9 ft</td><td>15:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 03</td><td>10:20</td><td>2.8 ft</td><td>16:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 04</td><td>11:10</td><td>2.9 ft</td><td>17:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 05</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Aug 06</td><td>12:50</td><td>3.4 ft</td><td>19:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Aug 07</td><td>13:40</td><td>3.8 ft</td><td>19:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Aug 08</td><td>14:30</td><td>4.1 ft</td><td>20:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Aug 09</td><td>15:20</td><td>4.4 ft</td><td>21:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Aug 10</td><td>16:10</td><td>4.6 ft</td><td>22:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 11</td><td>17:00</td><td>4.6 ft</td><td>23:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 12</td><td>17:50</td><td>4.4 ft</td><td>00:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Aug 13</td><td>18:40</td><td>4.2 ft</td><td>00:52</td><td>0.9 ft</td><td>🌕</td></tr>
      <tr><td>Sat Aug 14</td><td>19:30</td><td>3.8 ft</td><td>01:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Aug 15</td><td>20:20</td><td>3.4 ft</td><td>02:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Aug 16</td><td>21:10</td><td>3.1 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Aug 17</td><td>22:00</td><td>2.9 ft</td><td>04:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 18</td><td>22:50</td><td>2.8 ft</td><td>05:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Aug 19</td><td>23:40</td><td>2.9 ft</td><td>05:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 20</td><td>00:30</td><td>3.1 ft</td><td>06:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Aug 21</td><td>01:20</td><td>3.5 ft</td><td>07:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Aug 22</td><td>02:10</td><td>3.8 ft</td><td>08:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Aug 23</td><td>03:00</td><td>4.2 ft</td><td>09:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Aug 24</td><td>03:50</td><td>4.5 ft</td><td>10:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 25</td><td>04:40</td><td>4.6 ft</td><td>10:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 26</td><td>05:30</td><td>4.6 ft</td><td>11:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 27</td><td>06:20</td><td>4.4 ft</td><td>12:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Aug 28</td><td>07:10</td><td>4.1 ft</td><td>13:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Aug 29</td><td>08:00</td><td>3.7 ft</td><td>14:12</td><td>1.1 ft</td><td>🌑</td></tr>
      <tr><td>Mon Aug 30</td><td>08:50</td><td>3.3 ft</td><td>15:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Aug 31</td><td>09:40</td><td>3.0 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Sep 01</td><td>10:30</td><td>2.8 ft</td><td>16:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 02</td><td>11:20</td><td>2.8 ft</td><td>17:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 03</td><td>12:10</td><td>2.9 ft</td><td>18:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 04</td><td>13:00</td><td>3.2 ft</td><td>19:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Sep 05</td><td>13:50</td><td>3.5 ft</td><td>20:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Sep 06</td><td>14:40</td><td>3.9 ft</td><td>20:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Sep 07</td><td>15:30</td><td>4.3 ft</td><td>21:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Sep 08</td><td>16:20</td><td>4.5 ft</td><td>22:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 09</td><td>17:10</td><td>4.6 ft</td><td>23:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 10</td><td>18:00</td><td>4.5 ft</td><td>00:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 11</td><td>18:50</td><td>4.3 ft</td><td>01:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Sep 12</td><td>19:40</td><td>4.0 ft</td><td>01:52</td><td>1.0 ft</td><td>🌕</td></tr>
      <tr><td>Mon Sep 13</td><td>20:30</td><td>3.6 ft</td><td>02:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Sep 14</td><td>21:20</td><td>3.3 ft</td><td>03:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Sep 15</td><td>22:10</td><td>3.0 ft</td><td>04:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Sep 16</td><td>23:00</td><td>2.8 ft</td><td>05:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 17</td><td>23:50</td><td>2.8 ft</td><td>06:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Sep 18</td><td>00:40</td><td>3.0 ft</td><td>06:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Sep 19</td><td>01:30</td><td>3.3 ft</td><td>07:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Sep 20</td><td>02:20</td><td>3.6 ft</td><td>08:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Sep 21</td><td>03:10</td><td>4.0 ft</td><td>09:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Sep 22</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Sep 23</td><td>04:50</td><td>4.5 ft</td><td>11:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 24</td><td>05:40</td><td>4.6 ft</td><td>11:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 25</td><td>06:30</td><td>4.5 ft</td><td>12:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Sep 26</td><td>07:20</td><td>4.3 ft</td><td>13:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Sep 27</td><td>08:10</td><td>3.9 ft</td><td>14:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Sep 28</td><td>09:00</td><td>3.5 ft</td><td>15:12</td><td>1.2 ft</td><td>🌑</td></tr>
      <tr><td>Wed Sep 29</td><td>09:50</td><td>3.2 ft</td><td>16:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Sep 30</td><td>10:40</td><td>2.9 ft</td><td>16:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 01</td><td>11:30</td><td>2.8 ft</td><td>17:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 02</td><td>12:20</td><td>2.8 ft</td><td>18:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 03</td><td>13:10</td><td>3.0 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Oct 04</td><td>14:00</td><td>3.4 ft</td><td>20:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Oct 05</td><td>14:50</td><td>3.7 ft</td><td>21:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Oct 06</td><td>15:40</td><td>4.1 ft</td><td>21:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Oct 07</td><td>16:30</td><td>4.4 ft</td><td>22:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Oct 08</td><td>17:20</td><td>4.6 ft</td><td>23:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 09</td><td>18:10</td><td>4.6 ft</td><td>00:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Oct 10</td><td>19:00</td><td>4.5 ft</td><td>01:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Oct 11</td><td>19:50</td><td>4.2 ft</td><td>02:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Oct 12</td><td>20:40</td><td>3.8 ft</td><td>02:52</td><td>1.1 ft</td><td>🌕</td></tr>
      <tr><td>Wed Oct 13</td><td>21:30</td><td>3.4 ft</td><td>03:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Oct 14</td><td>22:20</td><td>3.1 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Oct 15</td><td>23:10</td><td>2.9 ft</td><td>05:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 16</td><td>00:00</td><td>2.8 ft</td><td>06:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 17</td><td>00:50</td><td>2.9 ft</td><td>07:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Oct 18</td><td>01:40</td><td>3.1 ft</td><td>07:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Oct 19</td><td>02:30</td><td>3.4 ft</td><td>08:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Oct 20</td><td>03:20</td><td>3.8 ft</td><td>09:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Oct 21</td><td>04:10</td><td>4.2 ft</td><td>10:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Oct 22</td><td>05:00</td><td>4.4 ft</td><td>11:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 23</td><td>05:50</td><td>4.6 ft</td><td>12:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Oct 24</td><td>06:40</td><td>4.6 ft</td><td>12:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Oct 25</td><td>07:30</td><td>4.4 ft</td><td>13:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Oct 26</td><td>08:20</td><td>4.1 ft</td><td>14:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Oct 27</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Oct 28</td><td>10:00</td><td>3.4 ft</td><td>16:12</td><td>1.3 ft</td><td>🌑</td></tr>
      <tr><td>Fri Oct 29</td><td>10:50</td><td>3.0 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Oct 30</td><td>11:40</td><td>2.8 ft</td><td>17:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 31</td><td>12:30</td><td>2.8 ft</td><td>18:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 01</td><td>13:20</td><td>2.9 ft</td><td>19:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 02</td><td>14:10</td><td>3.2 ft</td><td>20:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Nov 03</td><td>15:00</td><td>3.5 ft</td><td>21:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Nov 04</td><td>15:50</td><td>3.9 ft</td><td>22:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Nov 05</td><td>16:40</td><td>4.2 ft</td><td>22:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Nov 06</td><td>17:30</td><td>4.5 ft</td><td>23:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Nov 07</td><td>18:20</td><td>4.6 ft</td><td>00:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 08</td><td>19:10</td><td>4.5 ft</td><td>01:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 09</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Nov 10</td><td>20:50</td><td>4.0 ft</td><td>03:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Nov 11</td><td>21:40</td><td>3.6 ft</td><td>03:52</td><td>1.2 ft</td><td>🌕</td></tr>
      <tr><td>Fri Nov 12</td><td>22:30</td><td>3.3 ft</td><td>04:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Nov 13</td><td>23:20</td><td>3.0 ft</td><td>05:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 14</td><td>00:10</td><td>2.8 ft</td><td>06:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 15</td><td>01:00</td><td>2.8 ft</td><td>07:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Nov 16</td><td>01:50</td><td>3.0 ft</td><td>08:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Nov 17</td><td>02:40</td><td>3.2 ft</td><td>08:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Nov 18</td><td>03:30</td><td>3.6 ft</td><td>09:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Nov 19</td><td>04:20</td><td>4.0 ft</td><td>10:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Nov 20</td><td>05:10</td><td>4.3 ft</td><td>11:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Nov 21</td><td>06:00</td><td>4.5 ft</td><td>12:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 22</td><td>06:50</td><td>4.6 ft</td><td>13:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 23</td><td>07:40</td><td>4.5 ft</td><td>13:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Nov 24</td><td>08:30</td><td>4.3 ft</td><td>14:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Nov 25</td><td>09:20</td><td>3.9 ft</td><td>15:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Nov 26</td><td>10:10</td><td>3.6 ft</td><td>16:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Nov 27</td><td>11:00</td><td>3.2 ft</td><td>17:12</td><td>1.4 ft</td><td>🌑</td></tr>
      <tr><td>Sun Nov 28</td><td>11:50</td><td>2.9 ft</td><td>18:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 29</td><td>12:40</td><td>2.8 ft</td><td>18:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Nov 30</td><td>13:30</td><td>2.8 ft</td><td>19:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 01</td><td>14:20</td><td>3.0 ft</td><td>20:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Dec 02</td><td>15:10</td><td>3.3 ft</td><td>21:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Dec 03</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Dec 04</td><td>16:50</td><td>4.1 ft</td><td>23:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Dec 05</td><td>17:40</td><td>4.4 ft</td><td>23:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Dec 06</td><td>18:30</td><td>4.6 ft</td><td>00:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 07</td><td>19:20</td><td>4.6 ft</td><td>01:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 08</td><td>20:10</td><td>4.5 ft</td><td>02:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Dec 09</td><td>21:00</td><td>4.2 ft</td><td>03:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Dec 10</td><td>21:50</td><td>3.9 ft</td><td>04:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Dec 11</td><td>22:40</td><td>3.5 ft</td><td>04:52</td><td>1.3 ft</td><td>🌕</td></tr>
      <tr><td>Sun Dec 12</td><td>23:30</td><td>3.1 ft</td><td>05:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Dec 13</td><td>00:20</td><td>2.9 ft</td><td>06:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 14</td><td>01:10</td><td>2.8 ft</td><td>07:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 15</td><td>02:00</td><td>2.9 ft</td><td>08:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Dec 16</td><td>02:50</td><td>3.1 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Dec 17</td><td>03:40</td><td>3.4 ft</td><td>09:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Dec 18</td><td>04:30</td><td>3.8 ft</td><td>10:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Dec 19</td><td>05:20</td><td>4.1 ft</td><td>11:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Dec 20</td><td>06:10</td><td>4.4 ft</td><td>12:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Dec 21</td><td>07:00</td><td>4.6 ft</td><td>13:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 22</td><td>07:50</td><td>4.6 ft</td><td>14:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Dec 23</td><td>08:40</td><td>4.4 ft</td><td>14:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Dec 24</td><td>09:30</td><td>4.1 ft</td><td>15:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Dec 25</td><td>10:20</td><td>3.8 ft</td><td>16:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Dec 26</td><td>11:10</td><td>3.4 ft</td><td>17:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Dec 27</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td>🌑</td></tr>
      <tr><td>Tue Dec 28</td><td>12:50</td><td>2.9 ft</td><td>19:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 29</td><td>13:40</td><td>2.8 ft</td><td>19:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Dec 30</td><td>14:30</td><td>2.9 ft</td><td>20:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Dec 31</td><td>15:20</td><td>3.1 ft</td><td>21:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Jan 01</td><td>16:10</td><td>3.5 ft</td><td>22:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Jan 02</td><td>17:00</td><td>3.9 ft</td><td>23:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jan 03</td><td>17:50</td><td>4.2 ft</td><td>00:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jan 04</td><td>18:40</td><td>4.5 ft</td><td>00:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Jan 05</td><td>19:30</td><td>4.6 ft</td><td>01:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jan 06</td><td>20:20</td><td>4.6 ft</td><td>02:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jan 07</td><td>21:10</td><td>4.4 ft</td><td>03:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 08</td><td>22:00</td><td>4.1 ft</td><td>04:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Jan 09</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Jan 10</td><td>23:40</td><td>3.3 ft</td><td>05:52</td><td>1.4 ft</td><td>🌕</td></tr>
      <tr><td>Tue Jan 11</td><td>00:30</td><td>3.0 ft</td><td>06:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jan 12</td><td>01:20</td><td>2.8 ft</td><td>07:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Jan 13</td><td>02:10</td><td>2.8 ft</td><td>08:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 14</td><td>03:00</td><td>2.9 ft</td><td>09:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jan 15</td><td>03:50</td><td>3.2 ft</td><td>10:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Jan 16</td><td>04:40</td><td>3.6 ft</td><td>10:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Jan 17</td><td>05:30</td><td>4.0 ft</td><td>11:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Jan 18</td><td>06:20</td><td>4.3 ft</td><td>12:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Jan 19</td><td>07:10</td><td>4.5 ft</td><td>13:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jan 20</td><td>08:00</td><td>4.6 ft</td><td>14:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jan 21</td><td>08:50</td><td>4.5 ft</td><td>15:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Jan 22</td><td>09:40</td><td>4.3 ft</td><td>15:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jan 23</td><td>10:30</td><td>4.0 ft</td><td>16:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jan 24</td><td>11:20</td><td>3.6 ft</td><td>17:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Jan 25</td><td>12:10</td><td>3.2 ft</td><td>18:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Jan 26</td><td>13:00</td><td>3.0 ft</td><td>19:12</td><td>1.6 ft</td><td>🌑</td></tr>
      <tr><td>Thu Jan 27</td><td>13:50</td><td>2.8 ft</td><td>20:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 28</td><td>14:40</td><td>2.8 ft</td><td>20:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 29</td><td>15:30</td><td>3.0 ft</td><td>21:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 30</td><td>16:20</td><td>3.3 ft</td><td>22:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Jan 31</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Feb 01</td><td>18:00</td><td>4.0 ft</td><td>00:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Feb 02</td><td>18:50</td><td>4.4 ft</td><td>01:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Feb 03</td><td>19:40</td><td>4.5 ft</td><td>01:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 04</td><td>20:30</td><td>4.6 ft</td><td>02:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Feb 05</td><td>21:20</td><td>4.5 ft</td><td>03:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Feb 06</td><td>22:10</td><td>4.2 ft</td><td>04:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Feb 07</td><td>23:00</td><td>3.9 ft</td><td>05:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Feb 08</td><td>23:50</td><td>3.5 ft</td><td>06:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Feb 09</td><td>00:40</td><td>3.2 ft</td><td>06:52</td><td>1.5 ft</td><td>🌕</td></tr>
      <tr><td>Thu Feb 10</td><td>01:30</td><td>2.9 ft</td><td>07:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 11</td><td>02:20</td><td>2.8 ft</td><td>08:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Feb 12</td><td>03:10</td><td>2.9 ft</td><td>09:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Feb 13</td><td>04:00</td><td>3.1 ft</td><td>10:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Feb 14</td><td>04:50</td><td>3.4 ft</td><td>11:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Feb 15</td><td>05:40</td><td>3.8 ft</td><td>11:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Feb 16</td><td>06:30</td><td>4.1 ft</td><td>12:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Feb 17</td><td>07:20</td><td>4.4 ft</td><td>13:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Feb 18</td><td>08:10</td><td>4.6 ft</td><td>14:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Feb 19</td><td>09:00</td><td>4.6 ft</td><td>15:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Feb 20</td><td>09:50</td><td>4.4 ft</td><td>16:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 21</td><td>10:40</td><td>4.2 ft</td><td>16:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Feb 22</td><td>11:30</td><td>3.8 ft</td><td>17:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Feb 23</td><td>12:20</td><td>3.4 ft</td><td>18:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Feb 24</td><td>13:10</td><td>3.1 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Feb 25</td><td>14:00</td><td>2.9 ft</td><td>20:12</td><td>1.6 ft</td><td>🌑</td></tr>
      <tr><td>Sat Feb 26</td><td>14:50</td><td>2.8 ft</td><td>21:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Feb 27</td><td>15:40</td><td>2.9 ft</td><td>21:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Feb 28</td><td>16:30</td><td>3.1 ft</td><td>22:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Feb 29</td><td>17:20</td><td>3.5 ft</td><td>23:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Mar 01</td><td>18:10</td><td>3.8 ft</td><td>00:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Mar 02</td><td>19:00</td><td>4.2 ft</td><td>01:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Mar 03</td><td>19:50</td><td>4.5 ft</td><td>02:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Mar 04</td><td>20:40</td><td>4.6 ft</td><td>02:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Mar 05</td><td>21:30</td><td>4.6 ft</td><td>03:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Mar 06</td><td>22:20</td><td>4.4 ft</td><td>04:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 07</td><td>23:10</td><td>4.1 ft</td><td>05:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Mar 08</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Mar 09</td><td>00:50</td><td>3.3 ft</td><td>07:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Mar 10</td><td>01:40</td><td>3.0 ft</td><td>07:52</td><td>1.5 ft</td><td>🌕</td></tr>
      <tr><td>Sat Mar 11</td><td>02:30</td><td>2.8 ft</td><td>08:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Mar 12</td><td>03:20</td><td>2.8 ft</td><td>09:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Mar 13</td><td>04:10</td><td>2.9 ft</td><td>10:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 14</td><td>05:00</td><td>3.2 ft</td><td>11:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Mar 15</td><td>05:50</td><td>3.5 ft</td><td>12:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Mar 16</td><td>06:40</td><td>3.9 ft</td><td>12:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Mar 17</td><td>07:30</td><td>4.3 ft</td><td>13:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Mar 18</td><td>08:20</td><td>4.5 ft</td><td>14:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Mar 19</td><td>09:10</td><td>4.6 ft</td><td>15:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Mar 20</td><td>10:00</td><td>4.5 ft</td><td>16:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 21</td><td>10:50</td><td>4.3 ft</td><td>17:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Mar 22</td><td>11:40</td><td>4.0 ft</td><td>17:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Mar 23</td><td>12:30</td><td>3.6 ft</td><td>18:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Mar 24</td><td>13:20</td><td>3.3 ft</td><td>19:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Mar 25</td><td>14:10</td><td>3.0 ft</td><td>20:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Mar 26</td><td>15:00</td><td>2.8 ft</td><td>21:12</td><td>1.7 ft</td><td>🌑</td></tr>
      <tr><td>Mon Mar 27</td><td>15:50</td><td>2.8 ft</td><td>22:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 28</td><td>16:40</td><td>3.0 ft</td><td>22:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Mar 29</td><td>17:30</td><td>3.3 ft</td><td>23:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Mar 30</td><td>18:20</td><td>3.6 ft</td><td>00:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Mar 31</td><td>19:10</td><td>4.0 ft</td><td>01:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Apr 01</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Apr 02</td><td>20:50</td><td>4.5 ft</td><td>03:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Apr 03</td><td>21:40</td><td>4.6 ft</td><td>03:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Apr 04</td><td>22:30</td><td>4.5 ft</td><td>04:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Apr 05</td><td>23:20</td><td>4.3 ft</td><td>05:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Apr 06</td><td>00:10</td><td>3.9 ft</td><td>06:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Apr 07</td><td>01:00</td><td>3.5 ft</td><td>07:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Apr 08</td><td>01:50</td><td>3.2 ft</td><td>08:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Apr 09</td><td>02:40</td><td>2.9 ft</td><td>08:52</td><td>1.6 ft</td><td>🌕</td></tr>
      <tr><td>Mon Apr 10</td><td>03:30</td><td>2.8 ft</td><td>09:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Apr 11</td><td>04:20</td><td>2.8 ft</td><td>10:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Apr 12</td><td>05:10</td><td>3.0 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Apr 13</td><td>06:00</td><td>3.3 ft</td><td>12:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Apr 14</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Apr 15</td><td>07:40</td><td>4.1 ft</td><td>13:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Apr 16</td><td>08:30</td><td>4.4 ft</td><td>14:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Apr 17</td><td>09:20</td><td>4.6 ft</td><td>15:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Apr 18</td><td>10:10</td><td>4.6 ft</td><td>16:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Apr 19</td><td>11:00</td><td>4.5 ft</td><td>17:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 20</td><td>11:50</td><td>4.2 ft</td><td>18:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Apr 21</td><td>12:40</td><td>3.8 ft</td><td>18:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Apr 22</td><td>13:30</td><td>3.4 ft</td><td>19:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Apr 23</td><td>14:20</td><td>3.1 ft</td><td>20:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Apr 24</td><td>15:10</td><td>2.9 ft</td><td>21:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Apr 25</td><td>16:00</td><td>2.8 ft</td><td>22:12</td><td>1.7 ft</td><td>🌑</td></tr>
      <tr><td>Wed Apr 26</td><td>16:50</td><td>2.9 ft</td><td>23:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 27</td><td>17:40</td><td>3.1 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Apr 28</td><td>18:30</td><td>3.4 ft</td><td>00:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Apr 29</td><td>19:20</td><td>3.8 ft</td><td>01:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Apr 30</td><td>20:10</td><td>4.2 ft</td><td>02:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon May 01</td><td>21:00</td><td>4.4 ft</td><td>03:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue May 02</td><td>21:50</td><td>4.6 ft</td><td>04:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed May 03</td><td>22:40</td><td>4.6 ft</td><td>04:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu May 04</td><td>23:30</td><td>4.4 ft</td><td>05:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri May 05</td><td>00:20</td><td>4.1 ft</td><td>06:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat May 06</td><td>01:10</td><td>3.7 ft</td><td>07:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun May 07</td><td>02:00</td><td>3.4 ft</td><td>08:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon May 08</td><td>02:50</td><td>3.0 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue May 09</td><td>03:40</td><td>2.9 ft</td><td>09:52</td><td>1.6 ft</td><td>🌕</td></tr>
      <tr><td>Wed May 10</td><td>04:30</td><td>2.8 ft</td><td>10:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu May 11</td><td>05:20</td><td>2.9 ft</td><td>11:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri May 12</td><td>06:10</td><td>3.2 ft</td><td>12:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat May 13</td><td>07:00</td><td>3.5 ft</td><td>13:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun May 14</td><td>07:50</td><td>3.9 ft</td><td>14:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon May 15</td><td>08:40</td><td>4.2 ft</td><td>14:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue May 16</td><td>09:30</td><td>4.5 ft</td><td>15:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed May 17</td><td>10:20</td><td>4.6 ft</td><td>16:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu May 18</td><td>11:10</td><td>4.5 ft</td><td>17:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri May 19</td><td>12:00</td><td>4.3 ft</td><td>18:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat May 20</td><td>12:50</td><td>4.0 ft</td><td>19:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun May 21</td><td>13:40</td><td>3.7 ft</td><td>19:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon May 22</td><td>14:30</td><td>3.3 ft</td><td>20:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue May 23</td><td>15:20</td><td>3.0 ft</td><td>21:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed May 24</td><td>16:10</td><td>2.8 ft</td><td>22:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu May 25</td><td>17:00</td><td>2.8 ft</td><td>23:12</td><td>1.7 ft</td><td>🌑</td></tr>
      <tr><td>Fri May 26</td><td>17:50</td><td>3.0 ft</td><td>00:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat May 27</td><td>18:40</td><td>3.2 ft</td><td>00:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun May 28</td><td>19:30</td><td>3.6 ft</td><td>01:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon May 29</td><td>20:20</td><td>4.0 ft</td><td>02:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue May 30</td><td>21:10</td><td>4.3 ft</td><td>03:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed May 31</td><td>22:00</td><td>4.5 ft</td><td>04:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jun 01</td><td>22:50</td><td>4.6 ft</td><td>05:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jun 02</td><td>23:40</td><td>4.5 ft</td><td>05:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 03</td><td>00:30</td><td>4.3 ft</td><td>06:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jun 04</td><td>01:20</td><td>3.9 ft</td><td>07:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jun 05</td><td>02:10</td><td>3.6 ft</td><td>08:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Jun 06</td><td>03:00</td><td>3.2 ft</td><td>09:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Jun 07</td><td>03:50</td><td>2.9 ft</td><td>10:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jun 08</td><td>04:40</td><td>2.8 ft</td><td>10:52</td><td>1.7 ft</td><td>🌕</td></tr>
      <tr><td>Fri Jun 09</td><td>05:30</td><td>2.8 ft</td><td>11:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 10</td><td>06:20</td><td>3.0 ft</td><td>12:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 11</td><td>07:10</td><td>3.3 ft</td><td>13:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Jun 12</td><td>08:00</td><td>3.7 ft</td><td>14:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Jun 13</td><td>08:50</td><td>4.1 ft</td><td>15:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jun 14</td><td>09:40</td><td>4.4 ft</td><td>15:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jun 15</td><td>10:30</td><td>4.6 ft</td><td>16:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jun 16</td><td>11:20</td><td>4.6 ft</td><td>17:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Jun 17</td><td>12:10</td><td>4.5 ft</td><td>18:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 18</td><td>13:00</td><td>4.2 ft</td><td>19:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Jun 19</td><td>13:50</td><td>3.9 ft</td><td>20:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Jun 20</td><td>14:40</td><td>3.5 ft</td><td>20:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jun 21</td><td>15:30</td><td>3.1 ft</td><td>21:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Jun 22</td><td>16:20</td><td>2.9 ft</td><td>22:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jun 23</td><td>17:10</td><td>2.8 ft</td><td>23:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 24</td><td>18:00</td><td>2.9 ft</td><td>00:12</td><td>1.6 ft</td><td>🌑</td></tr>
      <tr><td>Sun Jun 25</td><td>18:50</td><td>3.1 ft</td><td>01:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Jun 26</td><td>19:40</td><td>3.4 ft</td><td>01:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Jun 27</td><td>20:30</td><td>3.8 ft</td><td>02:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Jun 28</td><td>21:20</td><td>4.1 ft</td><td>03:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Jun 29</td><td>22:10</td><td>4.4 ft</td><td>04:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jun 30</td><td>23:00</td><td>4.6 ft</td><td>05:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 01</td><td>23:50</td><td>4.6 ft</td><td>06:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 02</td><td>00:40</td><td>4.4 ft</td><td>06:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 03</td><td>01:30</td><td>4.1 ft</td><td>07:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Jul 04</td><td>02:20</td><td>3.8 ft</td><td>08:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Jul 05</td><td>03:10</td><td>3.4 ft</td><td>09:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jul 06</td><td>04:00</td><td>3.1 ft</td><td>10:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jul 07</td><td>04:50</td><td>2.9 ft</td><td>11:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 08</td><td>05:40</td><td>2.8 ft</td><td>11:52</td><td>1.7 ft</td><td>🌕</td></tr>
      <tr><td>Sun Jul 09</td><td>06:30</td><td>2.9 ft</td><td>12:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 10</td><td>07:20</td><td>3.1 ft</td><td>13:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jul 11</td><td>08:10</td><td>3.5 ft</td><td>14:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jul 12</td><td>09:00</td><td>3.9 ft</td><td>15:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Jul 13</td><td>09:50</td><td>4.2 ft</td><td>16:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Jul 14</td><td>10:40</td><td>4.5 ft</td><td>16:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jul 15</td><td>11:30</td><td>4.6 ft</td><td>17:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 16</td><td>12:20</td><td>4.6 ft</td><td>18:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 17</td><td>13:10</td><td>4.4 ft</td><td>19:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 18</td><td>14:00</td><td>4.1 ft</td><td>20:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jul 19</td><td>14:50</td><td>3.7 ft</td><td>21:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Jul 20</td><td>15:40</td><td>3.3 ft</td><td>21:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Jul 21</td><td>16:30</td><td>3.0 ft</td><td>22:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 22</td><td>17:20</td><td>2.8 ft</td><td>23:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jul 23</td><td>18:10</td><td>2.8 ft</td><td>00:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 24</td><td>19:00</td><td>2.9 ft</td><td>01:12</td><td>1.6 ft</td><td>🌑</td></tr>
      <tr><td>Tue Jul 25</td><td>19:50</td><td>3.2 ft</td><td>02:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Jul 26</td><td>20:40</td><td>3.6 ft</td><td>02:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Jul 27</td><td>21:30</td><td>4.0 ft</td><td>03:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jul 28</td><td>22:20</td><td>4.3 ft</td><td>04:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Jul 29</td><td>23:10</td><td>4.5 ft</td><td>05:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jul 30</td><td>00:00</td><td>4.6 ft</td><td>06:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 31</td><td>00:50</td><td>4.5 ft</td><td>07:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 01</td><td>01:40</td><td>4.3 ft</td><td>07:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Aug 02</td><td>02:30</td><td>4.0 ft</td><td>08:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Aug 03</td><td>03:20</td><td>3.6 ft</td><td>09:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Aug 04</td><td>04:10</td><td>3.2 ft</td><td>10:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Aug 05</td><td>05:00</td><td>3.0 ft</td><td>11:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Aug 06</td><td>05:50</td><td>2.8 ft</td><td>12:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Aug 07</td><td>06:40</td><td>2.8 ft</td><td>12:52</td><td>1.7 ft</td><td>🌕</td></tr>
      <tr><td>Tue Aug 08</td><td>07:30</td><td>3.0 ft</td><td>13:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 09</td><td>08:20</td><td>3.3 ft</td><td>14:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Aug 10</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Aug 11</td><td>10:00</td><td>4.0 ft</td><td>16:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Aug 12</td><td>10:50</td><td>4.3 ft</td><td>17:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Aug 13</td><td>11:40</td><td>4.5 ft</td><td>17:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Aug 14</td><td>12:30</td><td>4.6 ft</td><td>18:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 15</td><td>13:20</td><td>4.5 ft</td><td>19:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 16</td><td>14:10</td><td>4.2 ft</td><td>20:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Aug 17</td><td>15:00</td><td>3.9 ft</td><td>21:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Aug 18</td><td>15:50</td><td>3.5 ft</td><td>22:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Aug 19</td><td>16:40</td><td>3.2 ft</td><td>22:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Aug 20</td><td>17:30</td><td>2.9 ft</td><td>23:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Aug 21</td><td>18:20</td><td>2.8 ft</td><td>00:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Aug 22</td><td>19:10</td><td>2.9 ft</td><td>01:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 23</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td>🌑</td></tr>
      <tr><td>Thu Aug 24</td><td>20:50</td><td>3.4 ft</td><td>03:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Aug 25</td><td>21:40</td><td>3.7 ft</td><td>03:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Aug 26</td><td>22:30</td><td>4.1 ft</td><td>04:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Aug 27</td><td>23:20</td><td>4.4 ft</td><td>05:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Aug 28</td><td>00:10</td><td>4.6 ft</td><td>06:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 29</td><td>01:00</td><td>4.6 ft</td><td>07:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 30</td><td>01:50</td><td>4.4 ft</td><td>08:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Aug 31</td><td>02:40</td><td>4.2 ft</td><td>08:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Sep 01</td><td>03:30</td><td>3.8 ft</td><td>09:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Sep 02</td><td>04:20</td><td>3.4 ft</td><td>10:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Sep 03</td><td>05:10</td><td>3.1 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Sep 04</td><td>06:00</td><td>2.9 ft</td><td>12:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Sep 05</td><td>06:50</td><td>2.8 ft</td><td>13:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Sep 06</td><td>07:40</td><td>2.9 ft</td><td>13:52</td><td>1.6 ft</td><td>🌕</td></tr>
      <tr><td>Thu Sep 07</td><td>08:30</td><td>3.1 ft</td><td>14:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Sep 08</td><td>09:20</td><td>3.5 ft</td><td>15:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Sep 09</td><td>10:10</td><td>3.8 ft</td><td>16:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Sep 10</td><td>11:00</td><td>4.2 ft</td><td>17:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Sep 11</td><td>11:50</td><td>4.5 ft</td><td>18:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Sep 12</td><td>12:40</td><td>4.6 ft</td><td>18:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Sep 13</td><td>13:30</td><td>4.6 ft</td><td>19:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Sep 14</td><td>14:20</td><td>4.4 ft</td><td>20:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 15</td><td>15:10</td><td>4.1 ft</td><td>21:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Sep 16</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Sep 17</td><td>16:50</td><td>3.3 ft</td><td>23:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Sep 18</td><td>17:40</td><td>3.0 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Sep 19</td><td>18:30</td><td>2.8 ft</td><td>00:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Sep 20</td><td>19:20</td><td>2.8 ft</td><td>01:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 21</td><td>20:10</td><td>2.9 ft</td><td>02:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 22</td><td>21:00</td><td>3.2 ft</td><td>03:12</td><td>1.4 ft</td><td>🌑</td></tr>
      <tr><td>Sat Sep 23</td><td>21:50</td><td>3.5 ft</td><td>04:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Sep 24</td><td>22:40</td><td>3.9 ft</td><td>04:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Sep 25</td><td>23:30</td><td>4.3 ft</td><td>05:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Sep 26</td><td>00:20</td><td>4.5 ft</td><td>06:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Sep 27</td><td>01:10</td><td>4.6 ft</td><td>07:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Sep 28</td><td>02:00</td><td>4.5 ft</td><td>08:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 29</td><td>02:50</td><td>4.3 ft</td><td>09:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Sep 30</td><td>03:40</td><td>4.0 ft</td><td>09:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Oct 01</td><td>04:30</td><td>3.6 ft</td><td>10:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Oct 02</td><td>05:20</td><td>3.3 ft</td><td>11:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Oct 03</td><td>06:10</td><td>3.0 ft</td><td>12:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Oct 04</td><td>07:00</td><td>2.8 ft</td><td>13:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Oct 05</td><td>07:50</td><td>2.8 ft</td><td>14:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Oct 06</td><td>08:40</td><td>3.0 ft</td><td>14:52</td><td>1.6 ft</td><td>🌕</td></tr>
      <tr><td>Sat Oct 07</td><td>09:30</td><td>3.3 ft</td><td>15:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Oct 08</td><td>10:20</td><td>3.6 ft</td><td>16:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Oct 09</td><td>11:10</td><td>4.0 ft</td><td>17:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Oct 10</td><td>12:00</td><td>4.3 ft</td><td>18:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Oct 11</td><td>12:50</td><td>4.5 ft</td><td>19:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Oct 12</td><td>13:40</td><td>4.6 ft</td><td>19:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 13</td><td>14:30</td><td>4.5 ft</td><td>20:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 14</td><td>15:20</td><td>4.3 ft</td><td>21:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Oct 15</td><td>16:10</td><td>3.9 ft</td><td>22:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Oct 16</td><td>17:00</td><td>3.5 ft</td><td>23:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Oct 17</td><td>17:50</td><td>3.2 ft</td><td>00:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Oct 18</td><td>18:40</td><td>2.9 ft</td><td>00:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Oct 19</td><td>19:30</td><td>2.8 ft</td><td>01:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Oct 20</td><td>20:20</td><td>2.8 ft</td><td>02:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 21</td><td>21:10</td><td>3.0 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Oct 22</td><td>22:00</td><td>3.3 ft</td><td>04:12</td><td>1.4 ft</td><td>🌑</td></tr>
      <tr><td>Mon Oct 23</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Oct 24</td><td>23:40</td><td>4.1 ft</td><td>05:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Oct 25</td><td>00:30</td><td>4.4 ft</td><td>06:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Oct 26</td><td>01:20</td><td>4.6 ft</td><td>07:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 27</td><td>02:10</td><td>4.6 ft</td><td>08:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 28</td><td>03:00</td><td>4.5 ft</td><td>09:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 29</td><td>03:50</td><td>4.2 ft</td><td>10:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Oct 30</td><td>04:40</td><td>3.8 ft</td><td>10:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Oct 31</td><td>05:30</td><td>3.5 ft</td><td>11:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Nov 01</td><td>06:20</td><td>3.1 ft</td><td>12:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Nov 02</td><td>07:10</td><td>2.9 ft</td><td>13:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Nov 03</td><td>08:00</td><td>2.8 ft</td><td>14:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Nov 04</td><td>08:50</td><td>2.9 ft</td><td>15:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 05</td><td>09:40</td><td>3.1 ft</td><td>15:52</td><td>1.5 ft</td><td>🌕</td></tr>
      <tr><td>Mon Nov 06</td><td>10:30</td><td>3.4 ft</td><td>16:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Nov 07</td><td>11:20</td><td>3.8 ft</td><td>17:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Nov 08</td><td>12:10</td><td>4.2 ft</td><td>18:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Nov 09</td><td>13:00</td><td>4.4 ft</td><td>19:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Nov 10</td><td>13:50</td><td>4.6 ft</td><td>20:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Nov 11</td><td>14:40</td><td>4.6 ft</td><td>20:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 12</td><td>15:30</td><td>4.4 ft</td><td>21:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 13</td><td>16:20</td><td>4.1 ft</td><td>22:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Nov 14</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Nov 15</td><td>18:00</td><td>3.4 ft</td><td>00:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Nov 16</td><td>18:50</td><td>3.1 ft</td><td>01:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Nov 17</td><td>19:40</td><td>2.9 ft</td><td>01:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Nov 18</td><td>20:30</td><td>2.8 ft</td><td>02:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Nov 19</td><td>21:20</td><td>2.9 ft</td><td>03:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 20</td><td>22:10</td><td>3.2 ft</td><td>04:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Nov 21</td><td>23:00</td><td>3.5 ft</td><td>05:12</td><td>1.3 ft</td><td>🌑</td></tr>
      <tr><td>Wed Nov 22</td><td>23:50</td><td>3.9 ft</td><td>06:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Nov 23</td><td>00:40</td><td>4.2 ft</td><td>06:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Nov 24</td><td>01:30</td><td>4.5 ft</td><td>07:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Nov 25</td><td>02:20</td><td>4.6 ft</td><td>08:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 26</td><td>03:10</td><td>4.5 ft</td><td>09:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 27</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Nov 28</td><td>04:50</td><td>4.0 ft</td><td>11:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Nov 29</td><td>05:40</td><td>3.7 ft</td><td>11:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Nov 30</td><td>06:30</td><td>3.3 ft</td><td>12:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Dec 01</td><td>07:20</td><td>3.0 ft</td><td>13:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Dec 02</td><td>08:10</td><td>2.8 ft</td><td>14:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Dec 03</td><td>09:00</td><td>2.8 ft</td><td>15:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Dec 04</td><td>09:50</td><td>3.0 ft</td><td>16:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 05</td><td>10:40</td><td>3.2 ft</td><td>16:52</td><td>1.4 ft</td><td>🌕</td></tr>
      <tr><td>Wed Dec 06</td><td>11:30</td><td>3.6 ft</td><td>17:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Dec 07</td><td>12:20</td><td>4.0 ft</td><td>18:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Dec 08</td><td>13:10</td><td>4.3 ft</td><td>19:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Dec 09</td><td>14:00</td><td>4.5 ft</td><td>20:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 10</td><td>14:50</td><td>4.6 ft</td><td>21:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Dec 11</td><td>15:40</td><td>4.5 ft</td><td>21:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Dec 12</td><td>16:30</td><td>4.3 ft</td><td>22:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Dec 13</td><td>17:20</td><td>3.9 ft</td><td>23:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Dec 14</td><td>18:10</td><td>3.6 ft</td><td>00:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Dec 15</td><td>19:00</td><td>3.2 ft</td><td>01:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Dec 16</td><td>19:50</td><td>2.9 ft</td><td>02:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 17</td><td>20:40</td><td>2.8 ft</td><td>02:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Dec 18</td><td>21:30</td><td>2.8 ft</td><td>03:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Dec 19</td><td>22:20</td><td>3.0 ft</td><td>04:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 20</td><td>23:10</td><td>3.3 ft</td><td>05:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Dec 21</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td>🌑</td></tr>
      <tr><td>Fri Dec 22</td><td>00:50</td><td>4.1 ft</td><td>07:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Dec 23</td><td>01:40</td><td>4.4 ft</td><td>07:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Dec 24</td><td>02:30</td><td>4.6 ft</td><td>08:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Dec 25</td><td>03:20</td><td>4.6 ft</td><td>09:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 26</td><td>04:10</td><td>4.5 ft</td><td>10:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 27</td><td>05:00</td><td>4.2 ft</td><td>11:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Dec 28</td><td>05:50</td><td>3.9 ft</td><td>12:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Dec 29</td><td>06:40</td><td>3.5 ft</td><td>12:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Dec 30</td><td>07:30</td><td>3.1 ft</td><td>13:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Dec 31</td><td>08:20</td><td>2.9 ft</td><td>14:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 01</td><td>09:10</td><td>2.8 ft</td><td>15:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jan 02</td><td>10:00</td><td>2.9 ft</td><td>16:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jan 03</td><td>10:50</td><td>3.1 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Jan 04</td><td>11:40</td><td>3.4 ft</td><td>17:52</td><td>1.3 ft</td><td>🌕</td></tr>
      <tr><td>Fri Jan 05</td><td>12:30</td><td>3.8 ft</td><td>18:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Jan 06</td><td>13:20</td><td>4.1 ft</td><td>19:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Jan 07</td><td>14:10</td><td>4.4 ft</td><td>20:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jan 08</td><td>15:00</td><td>4.6 ft</td><td>21:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jan 09</td><td>15:50</td><td>4.6 ft</td><td>22:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jan 10</td><td>16:40</td><td>4.4 ft</td><td>22:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jan 11</td><td>17:30</td><td>4.1 ft</td><td>23:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jan 12</td><td>18:20</td><td>3.8 ft</td><td>00:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Jan 13</td><td>19:10</td><td>3.4 ft</td><td>01:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Jan 14</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Jan 15</td><td>20:50</td><td>2.9 ft</td><td>03:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jan 16</td><td>21:40</td><td>2.8 ft</td><td>03:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jan 17</td><td>22:30</td><td>2.9 ft</td><td>04:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jan 18</td><td>23:20</td><td>3.1 ft</td><td>05:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jan 19</td><td>00:10</td><td>3.5 ft</td><td>06:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Jan 20</td><td>01:00</td><td>3.9 ft</td><td>07:12</td><td>1.0 ft</td><td>🌑</td></tr>
      <tr><td>Sun Jan 21</td><td>01:50</td><td>4.2 ft</td><td>08:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Jan 22</td><td>02:40</td><td>4.5 ft</td><td>08:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Jan 23</td><td>03:30</td><td>4.6 ft</td><td>09:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jan 24</td><td>04:20</td><td>4.6 ft</td><td>10:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jan 25</td><td>05:10</td><td>4.4 ft</td><td>11:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 26</td><td>06:00</td><td>4.1 ft</td><td>12:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Jan 27</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Jan 28</td><td>07:40</td><td>3.3 ft</td><td>13:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Jan 29</td><td>08:30</td><td>3.0 ft</td><td>14:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jan 30</td><td>09:20</td><td>2.8 ft</td><td>15:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jan 31</td><td>10:10</td><td>2.8 ft</td><td>16:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Feb 01</td><td>11:00</td><td>2.9 ft</td><td>17:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 02</td><td>11:50</td><td>3.2 ft</td><td>18:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Feb 03</td><td>12:40</td><td>3.6 ft</td><td>18:52</td><td>1.2 ft</td><td>🌕</td></tr>
      <tr><td>Sun Feb 04</td><td>13:30</td><td>3.9 ft</td><td>19:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Feb 05</td><td>14:20</td><td>4.3 ft</td><td>20:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Feb 06</td><td>15:10</td><td>4.5 ft</td><td>21:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Feb 07</td><td>16:00</td><td>4.6 ft</td><td>22:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Feb 08</td><td>16:50</td><td>4.5 ft</td><td>23:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 09</td><td>17:40</td><td>4.3 ft</td><td>23:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Feb 10</td><td>18:30</td><td>4.0 ft</td><td>00:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Feb 11</td><td>19:20</td><td>3.6 ft</td><td>01:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Feb 12</td><td>20:10</td><td>3.2 ft</td><td>02:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Feb 13</td><td>21:00</td><td>3.0 ft</td><td>03:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Feb 14</td><td>21:50</td><td>2.8 ft</td><td>04:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Feb 15</td><td>22:40</td><td>2.8 ft</td><td>04:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Feb 16</td><td>23:30</td><td>3.0 ft</td><td>05:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Feb 17</td><td>00:20</td><td>3.3 ft</td><td>06:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Feb 18</td><td>01:10</td><td>3.7 ft</td><td>07:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Feb 19</td><td>02:00</td><td>4.0 ft</td><td>08:12</td><td>0.9 ft</td><td>🌑</td></tr>
      <tr><td>Tue Feb 20</td><td>02:50</td><td>4.3 ft</td><td>09:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Feb 21</td><td>03:40</td><td>4.5 ft</td><td>09:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Feb 22</td><td>04:30</td><td>4.6 ft</td><td>10:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 23</td><td>05:20</td><td>4.5 ft</td><td>11:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Feb 24</td><td>06:10</td><td>4.2 ft</td><td>12:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Feb 25</td><td>07:00</td><td>3.9 ft</td><td>13:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Feb 26</td><td>07:50</td><td>3.5 ft</td><td>14:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Feb 27</td><td>08:40</td><td>3.2 ft</td><td>14:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Feb 28</td><td>09:30</td><td>2.9 ft</td><td>15:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Mar 01</td><td>10:20</td><td>2.8 ft</td><td>16:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Mar 02</td><td>11:10</td><td>2.9 ft</td><td>17:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Mar 03</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Mar 04</td><td>12:50</td><td>3.4 ft</td><td>19:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Mar 05</td><td>13:40</td><td>3.7 ft</td><td>19:52</td><td>1.1 ft</td><td>🌕</td></tr>
      <tr><td>Tue Mar 06</td><td>14:30</td><td>4.1 ft</td><td>20:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Mar 07</td><td>15:20</td><td>4.4 ft</td><td>21:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 08</td><td>16:10</td><td>4.6 ft</td><td>22:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Mar 09</td><td>17:00</td><td>4.6 ft</td><td>23:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Mar 10</td><td>17:50</td><td>4.4 ft</td><td>00:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Mar 11</td><td>18:40</td><td>4.2 ft</td><td>00:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Mar 12</td><td>19:30</td><td>3.8 ft</td><td>01:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Mar 13</td><td>20:20</td><td>3.4 ft</td><td>02:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Mar 14</td><td>21:10</td><td>3.1 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Mar 15</td><td>22:00</td><td>2.9 ft</td><td>04:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Mar 16</td><td>22:50</td><td>2.8 ft</td><td>05:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Mar 17</td><td>23:40</td><td>2.9 ft</td><td>05:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Mar 18</td><td>00:30</td><td>3.1 ft</td><td>06:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Mar 19</td><td>01:20</td><td>3.5 ft</td><td>07:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Mar 20</td><td>02:10</td><td>3.8 ft</td><td>08:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Mar 21</td><td>03:00</td><td>4.2 ft</td><td>09:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Thu Mar 22</td><td>03:50</td><td>4.5 ft</td><td>10:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Mar 23</td><td>04:40</td><td>4.6 ft</td><td>10:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Mar 24</td><td>05:30</td><td>4.6 ft</td><td>11:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Mar 25</td><td>06:20</td><td>4.4 ft</td><td>12:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Mar 26</td><td>07:10</td><td>4.1 ft</td><td>13:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Mar 27</td><td>08:00</td><td>3.7 ft</td><td>14:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Mar 28</td><td>08:50</td><td>3.3 ft</td><td>15:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Mar 29</td><td>09:40</td><td>3.0 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Mar 30</td><td>10:30</td><td>2.8 ft</td><td>16:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Mar 31</td><td>11:20</td><td>2.8 ft</td><td>17:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Apr 01</td><td>12:10</td><td>2.9 ft</td><td>18:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Apr 02</td><td>13:00</td><td>3.2 ft</td><td>19:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Apr 03</td><td>13:50</td><td>3.5 ft</td><td>20:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Apr 04</td><td>14:40</td><td>3.9 ft</td><td>20:52</td><td>1.0 ft</td><td>🌕</td></tr>
      <tr><td>Thu Apr 05</td><td>15:30</td><td>4.3 ft</td><td>21:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Apr 06</td><td>16:20</td><td>4.5 ft</td><td>22:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Apr 07</td><td>17:10</td><td>4.6 ft</td><td>23:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Apr 08</td><td>18:00</td><td>4.5 ft</td><td>00:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Apr 09</td><td>18:50</td><td>4.3 ft</td><td>01:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Apr 10</td><td>19:40</td><td>4.0 ft</td><td>01:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Apr 11</td><td>20:30</td><td>3.6 ft</td><td>02:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Apr 12</td><td>21:20</td><td>3.3 ft</td><td>03:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Apr 13</td><td>22:10</td><td>3.0 ft</td><td>04:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Apr 14</td><td>23:00</td><td>2.8 ft</td><td>05:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Apr 15</td><td>23:50</td><td>2.8 ft</td><td>06:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Apr 16</td><td>00:40</td><td>3.0 ft</td><td>06:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Apr 17</td><td>01:30</td><td>3.3 ft</td><td>07:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Apr 18</td><td>02:20</td><td>3.6 ft</td><td>08:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Apr 19</td><td>03:10</td><td>4.0 ft</td><td>09:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Apr 20</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Sat Apr 21</td><td>04:50</td><td>4.5 ft</td><td>11:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Apr 22</td><td>05:40</td><td>4.6 ft</td><td>11:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Apr 23</td><td>06:30</td><td>4.5 ft</td><td>12:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Apr 24</td><td>07:20</td><td>4.3 ft</td><td>13:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Apr 25</td><td>08:10</td><td>3.9 ft</td><td>14:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Apr 26</td><td>09:00</td><td>3.5 ft</td><td>15:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Apr 27</td><td>09:50</td><td>3.2 ft</td><td>16:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Apr 28</td><td>10:40</td><td>2.9 ft</td><td>16:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Apr 29</td><td>11:30</td><td>2.8 ft</td><td>17:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Apr 30</td><td>12:20</td><td>2.8 ft</td><td>18:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue May 01</td><td>13:10</td><td>3.0 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed May 02</td><td>14:00</td><td>3.3 ft</td><td>20:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu May 03</td><td>14:50</td><td>3.7 ft</td><td>21:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri May 04</td><td>15:40</td><td>4.1 ft</td><td>21:52</td><td>0.9 ft</td><td>🌕</td></tr>
      <tr><td>Sat May 05</td><td>16:30</td><td>4.4 ft</td><td>22:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun May 06</td><td>17:20</td><td>4.6 ft</td><td>23:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon May 07</td><td>18:10</td><td>4.6 ft</td><td>00:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue May 08</td><td>19:00</td><td>4.5 ft</td><td>01:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed May 09</td><td>19:50</td><td>4.2 ft</td><td>02:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu May 10</td><td>20:40</td><td>3.8 ft</td><td>02:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri May 11</td><td>21:30</td><td>3.5 ft</td><td>03:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat May 12</td><td>22:20</td><td>3.1 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun May 13</td><td>23:10</td><td>2.9 ft</td><td>05:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon May 14</td><td>00:00</td><td>2.8 ft</td><td>06:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue May 15</td><td>00:50</td><td>2.9 ft</td><td>07:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed May 16</td><td>01:40</td><td>3.1 ft</td><td>07:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu May 17</td><td>02:30</td><td>3.4 ft</td><td>08:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri May 18</td><td>03:20</td><td>3.8 ft</td><td>09:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat May 19</td><td>04:10</td><td>4.2 ft</td><td>10:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun May 20</td><td>05:00</td><td>4.4 ft</td><td>11:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Mon May 21</td><td>05:50</td><td>4.6 ft</td><td>12:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue May 22</td><td>06:40</td><td>4.6 ft</td><td>12:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed May 23</td><td>07:30</td><td>4.4 ft</td><td>13:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu May 24</td><td>08:20</td><td>4.1 ft</td><td>14:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri May 25</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat May 26</td><td>10:00</td><td>3.4 ft</td><td>16:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun May 27</td><td>10:50</td><td>3.1 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon May 28</td><td>11:40</td><td>2.9 ft</td><td>17:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue May 29</td><td>12:30</td><td>2.8 ft</td><td>18:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed May 30</td><td>13:20</td><td>2.9 ft</td><td>19:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu May 31</td><td>14:10</td><td>3.2 ft</td><td>20:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jun 01</td><td>15:00</td><td>3.5 ft</td><td>21:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Jun 02</td><td>15:50</td><td>3.9 ft</td><td>22:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Jun 03</td><td>16:40</td><td>4.2 ft</td><td>22:52</td><td>0.8 ft</td><td>🌕</td></tr>
      <tr><td>Mon Jun 04</td><td>17:30</td><td>4.5 ft</td><td>23:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Jun 05</td><td>18:20</td><td>4.6 ft</td><td>00:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jun 06</td><td>19:10</td><td>4.5 ft</td><td>01:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jun 07</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Jun 08</td><td>20:50</td><td>4.0 ft</td><td>03:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Jun 09</td><td>21:40</td><td>3.7 ft</td><td>03:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Jun 10</td><td>22:30</td><td>3.3 ft</td><td>04:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Jun 11</td><td>23:20</td><td>3.0 ft</td><td>05:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 12</td><td>00:10</td><td>2.8 ft</td><td>06:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jun 13</td><td>01:00</td><td>2.8 ft</td><td>07:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Jun 14</td><td>01:50</td><td>3.0 ft</td><td>08:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jun 15</td><td>02:40</td><td>3.2 ft</td><td>08:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Jun 16</td><td>03:30</td><td>3.6 ft</td><td>09:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Jun 17</td><td>04:20</td><td>4.0 ft</td><td>10:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jun 18</td><td>05:10</td><td>4.3 ft</td><td>11:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jun 19</td><td>06:00</td><td>4.5 ft</td><td>12:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Wed Jun 20</td><td>06:50</td><td>4.6 ft</td><td>13:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jun 21</td><td>07:40</td><td>4.5 ft</td><td>13:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jun 22</td><td>08:30</td><td>4.3 ft</td><td>14:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Jun 23</td><td>09:20</td><td>4.0 ft</td><td>15:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Jun 24</td><td>10:10</td><td>3.6 ft</td><td>16:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Jun 25</td><td>11:00</td><td>3.2 ft</td><td>17:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Jun 26</td><td>11:50</td><td>2.9 ft</td><td>18:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jun 27</td><td>12:40</td><td>2.8 ft</td><td>18:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Jun 28</td><td>13:30</td><td>2.8 ft</td><td>19:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Jun 29</td><td>14:20</td><td>3.0 ft</td><td>20:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jun 30</td><td>15:10</td><td>3.3 ft</td><td>21:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Jul 01</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Jul 02</td><td>16:50</td><td>4.1 ft</td><td>23:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Jul 03</td><td>17:40</td><td>4.4 ft</td><td>23:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Wed Jul 04</td><td>18:30</td><td>4.6 ft</td><td>00:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jul 05</td><td>19:20</td><td>4.6 ft</td><td>01:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jul 06</td><td>20:10</td><td>4.5 ft</td><td>02:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jul 07</td><td>21:00</td><td>4.2 ft</td><td>03:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jul 08</td><td>21:50</td><td>3.9 ft</td><td>04:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jul 09</td><td>22:40</td><td>3.5 ft</td><td>04:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Jul 10</td><td>23:30</td><td>3.1 ft</td><td>05:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Jul 11</td><td>00:20</td><td>2.9 ft</td><td>06:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jul 12</td><td>01:10</td><td>2.8 ft</td><td>07:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Jul 13</td><td>02:00</td><td>2.9 ft</td><td>08:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 14</td><td>02:50</td><td>3.1 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Jul 15</td><td>03:40</td><td>3.4 ft</td><td>09:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Jul 16</td><td>04:30</td><td>3.8 ft</td><td>10:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Jul 17</td><td>05:20</td><td>4.1 ft</td><td>11:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jul 18</td><td>06:10</td><td>4.4 ft</td><td>12:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jul 19</td><td>07:00</td><td>4.6 ft</td><td>13:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Fri Jul 20</td><td>07:50</td><td>4.6 ft</td><td>14:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 21</td><td>08:40</td><td>4.4 ft</td><td>14:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jul 22</td><td>09:30</td><td>4.1 ft</td><td>15:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Jul 23</td><td>10:20</td><td>3.8 ft</td><td>16:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Jul 24</td><td>11:10</td><td>3.4 ft</td><td>17:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jul 25</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Jul 26</td><td>12:50</td><td>2.9 ft</td><td>19:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jul 27</td><td>13:40</td><td>2.8 ft</td><td>19:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jul 28</td><td>14:30</td><td>2.9 ft</td><td>20:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 29</td><td>15:20</td><td>3.1 ft</td><td>21:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Jul 30</td><td>16:10</td><td>3.5 ft</td><td>22:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Jul 31</td><td>17:00</td><td>3.9 ft</td><td>23:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Aug 01</td><td>17:50</td><td>4.2 ft</td><td>00:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Aug 02</td><td>18:40</td><td>4.5 ft</td><td>00:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Fri Aug 03</td><td>19:30</td><td>4.6 ft</td><td>01:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Aug 04</td><td>20:20</td><td>4.6 ft</td><td>02:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Aug 05</td><td>21:10</td><td>4.4 ft</td><td>03:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Aug 06</td><td>22:00</td><td>4.1 ft</td><td>04:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Aug 07</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Aug 08</td><td>23:40</td><td>3.3 ft</td><td>05:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Aug 09</td><td>00:30</td><td>3.0 ft</td><td>06:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 10</td><td>01:20</td><td>2.8 ft</td><td>07:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Aug 11</td><td>02:10</td><td>2.8 ft</td><td>08:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Aug 12</td><td>03:00</td><td>2.9 ft</td><td>09:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Aug 13</td><td>03:50</td><td>3.2 ft</td><td>10:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Aug 14</td><td>04:40</td><td>3.6 ft</td><td>10:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Aug 15</td><td>05:30</td><td>3.9 ft</td><td>11:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Aug 16</td><td>06:20</td><td>4.3 ft</td><td>12:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Aug 17</td><td>07:10</td><td>4.5 ft</td><td>13:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Aug 18</td><td>08:00</td><td>4.6 ft</td><td>14:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Sun Aug 19</td><td>08:50</td><td>4.5 ft</td><td>15:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Aug 20</td><td>09:40</td><td>4.3 ft</td><td>15:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Aug 21</td><td>10:30</td><td>4.0 ft</td><td>16:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Aug 22</td><td>11:20</td><td>3.6 ft</td><td>17:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Aug 23</td><td>12:10</td><td>3.2 ft</td><td>18:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Aug 24</td><td>13:00</td><td>3.0 ft</td><td>19:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Aug 25</td><td>13:50</td><td>2.8 ft</td><td>20:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Aug 26</td><td>14:40</td><td>2.8 ft</td><td>20:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Aug 27</td><td>15:30</td><td>3.0 ft</td><td>21:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 28</td><td>16:20</td><td>3.3 ft</td><td>22:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Aug 29</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Aug 30</td><td>18:00</td><td>4.0 ft</td><td>00:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Aug 31</td><td>18:50</td><td>4.3 ft</td><td>01:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Sep 01</td><td>19:40</td><td>4.5 ft</td><td>01:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Sun Sep 02</td><td>20:30</td><td>4.6 ft</td><td>02:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Sep 03</td><td>21:20</td><td>4.5 ft</td><td>03:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Sep 04</td><td>22:10</td><td>4.2 ft</td><td>04:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Sep 05</td><td>23:00</td><td>3.9 ft</td><td>05:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Sep 06</td><td>23:50</td><td>3.5 ft</td><td>06:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Sep 07</td><td>00:40</td><td>3.2 ft</td><td>06:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Sep 08</td><td>01:30</td><td>2.9 ft</td><td>07:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Sep 09</td><td>02:20</td><td>2.8 ft</td><td>08:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Sep 10</td><td>03:10</td><td>2.9 ft</td><td>09:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Sep 11</td><td>04:00</td><td>3.0 ft</td><td>10:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Sep 12</td><td>04:50</td><td>3.4 ft</td><td>11:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Sep 13</td><td>05:40</td><td>3.7 ft</td><td>11:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Sep 14</td><td>06:30</td><td>4.1 ft</td><td>12:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Sep 15</td><td>07:20</td><td>4.4 ft</td><td>13:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Sep 16</td><td>08:10</td><td>4.6 ft</td><td>14:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Sep 17</td><td>09:00</td><td>4.6 ft</td><td>15:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Tue Sep 18</td><td>09:50</td><td>4.4 ft</td><td>16:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Sep 19</td><td>10:40</td><td>4.2 ft</td><td>16:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Sep 20</td><td>11:30</td><td>3.8 ft</td><td>17:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Sep 21</td><td>12:20</td><td>3.4 ft</td><td>18:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Sep 22</td><td>13:10</td><td>3.1 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Sep 23</td><td>14:00</td><td>2.9 ft</td><td>20:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Sep 24</td><td>14:50</td><td>2.8 ft</td><td>21:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Sep 25</td><td>15:40</td><td>2.9 ft</td><td>21:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Sep 26</td><td>16:30</td><td>3.1 ft</td><td>22:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Sep 27</td><td>17:20</td><td>3.4 ft</td><td>23:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Sep 28</td><td>18:10</td><td>3.8 ft</td><td>00:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Sep 29</td><td>19:00</td><td>4.2 ft</td><td>01:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Sep 30</td><td>19:50</td><td>4.5 ft</td><td>02:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Oct 01</td><td>20:40</td><td>4.6 ft</td><td>02:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Tue Oct 02</td><td>21:30</td><td>4.6 ft</td><td>03:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Oct 03</td><td>22:20</td><td>4.4 ft</td><td>04:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Oct 04</td><td>23:10</td><td>4.1 ft</td><td>05:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Oct 05</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Oct 06</td><td>00:50</td><td>3.3 ft</td><td>07:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Oct 07</td><td>01:40</td><td>3.0 ft</td><td>07:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Oct 08</td><td>02:30</td><td>2.8 ft</td><td>08:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Oct 09</td><td>03:20</td><td>2.8 ft</td><td>09:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Oct 10</td><td>04:10</td><td>2.9 ft</td><td>10:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Oct 11</td><td>05:00</td><td>3.2 ft</td><td>11:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Oct 12</td><td>05:50</td><td>3.5 ft</td><td>12:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Oct 13</td><td>06:40</td><td>3.9 ft</td><td>12:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Oct 14</td><td>07:30</td><td>4.3 ft</td><td>13:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Oct 15</td><td>08:20</td><td>4.5 ft</td><td>14:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Oct 16</td><td>09:10</td><td>4.6 ft</td><td>15:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Oct 17</td><td>10:00</td><td>4.5 ft</td><td>16:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Thu Oct 18</td><td>10:50</td><td>4.3 ft</td><td>17:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Oct 19</td><td>11:40</td><td>4.0 ft</td><td>17:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Oct 20</td><td>12:30</td><td>3.6 ft</td><td>18:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Oct 21</td><td>13:20</td><td>3.3 ft</td><td>19:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Oct 22</td><td>14:10</td><td>3.0 ft</td><td>20:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Oct 23</td><td>15:00</td><td>2.8 ft</td><td>21:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Oct 24</td><td>15:50</td><td>2.8 ft</td><td>22:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Oct 25</td><td>16:40</td><td>3.0 ft</td><td>22:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 26</td><td>17:30</td><td>3.3 ft</td><td>23:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Oct 27</td><td>18:20</td><td>3.6 ft</td><td>00:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Oct 28</td><td>19:10</td><td>4.0 ft</td><td>01:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Oct 29</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Oct 30</td><td>20:50</td><td>4.5 ft</td><td>03:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Oct 31</td><td>21:40</td><td>4.6 ft</td><td>03:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Thu Nov 01</td><td>22:30</td><td>4.5 ft</td><td>04:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Nov 02</td><td>23:20</td><td>4.3 ft</td><td>05:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Nov 03</td><td>00:10</td><td>3.9 ft</td><td>06:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Nov 04</td><td>01:00</td><td>3.5 ft</td><td>07:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Nov 05</td><td>01:50</td><td>3.2 ft</td><td>08:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Nov 06</td><td>02:40</td><td>2.9 ft</td><td>08:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Nov 07</td><td>03:30</td><td>2.8 ft</td><td>09:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Nov 08</td><td>04:20</td><td>2.8 ft</td><td>10:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Nov 09</td><td>05:10</td><td>3.0 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Nov 10</td><td>06:00</td><td>3.3 ft</td><td>12:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Nov 11</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Nov 12</td><td>07:40</td><td>4.1 ft</td><td>13:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Nov 13</td><td>08:30</td><td>4.4 ft</td><td>14:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Nov 14</td><td>09:20</td><td>4.6 ft</td><td>15:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Nov 15</td><td>10:10</td><td>4.6 ft</td><td>16:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Nov 16</td><td>11:00</td><td>4.5 ft</td><td>17:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Sat Nov 17</td><td>11:50</td><td>4.2 ft</td><td>18:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Nov 18</td><td>12:40</td><td>3.8 ft</td><td>18:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Nov 19</td><td>13:30</td><td>3.5 ft</td><td>19:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Nov 20</td><td>14:20</td><td>3.1 ft</td><td>20:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Nov 21</td><td>15:10</td><td>2.9 ft</td><td>21:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Nov 22</td><td>16:00</td><td>2.8 ft</td><td>22:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Nov 23</td><td>16:50</td><td>2.9 ft</td><td>23:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Nov 24</td><td>17:40</td><td>3.1 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Nov 25</td><td>18:30</td><td>3.4 ft</td><td>00:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Nov 26</td><td>19:20</td><td>3.8 ft</td><td>01:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Nov 27</td><td>20:10</td><td>4.2 ft</td><td>02:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Nov 28</td><td>21:00</td><td>4.4 ft</td><td>03:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Nov 29</td><td>21:50</td><td>4.6 ft</td><td>04:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Nov 30</td><td>22:40</td><td>4.6 ft</td><td>04:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Sat Dec 01</td><td>23:30</td><td>4.4 ft</td><td>05:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Dec 02</td><td>00:20</td><td>4.1 ft</td><td>06:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Dec 03</td><td>01:10</td><td>3.8 ft</td><td>07:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Dec 04</td><td>02:00</td><td>3.4 ft</td><td>08:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Dec 05</td><td>02:50</td><td>3.1 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Dec 06</td><td>03:40</td><td>2.9 ft</td><td>09:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Dec 07</td><td>04:30</td><td>2.8 ft</td><td>10:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Dec 08</td><td>05:20</td><td>2.9 ft</td><td>11:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 09</td><td>06:10</td><td>3.2 ft</td><td>12:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Dec 10</td><td>07:00</td><td>3.5 ft</td><td>13:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Dec 11</td><td>07:50</td><td>3.9 ft</td><td>14:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Dec 12</td><td>08:40</td><td>4.2 ft</td><td>14:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Dec 13</td><td>09:30</td><td>4.5 ft</td><td>15:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Dec 14</td><td>10:20</td><td>4.6 ft</td><td>16:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Dec 15</td><td>11:10</td><td>4.5 ft</td><td>17:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 16</td><td>12:00</td><td>4.4 ft</td><td>18:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Mon Dec 17</td><td>12:50</td><td>4.0 ft</td><td>19:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Dec 18</td><td>13:40</td><td>3.7 ft</td><td>19:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Dec 19</td><td>14:30</td><td>3.3 ft</td><td>20:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Dec 20</td><td>15:20</td><td>3.0 ft</td><td>21:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Dec 21</td><td>16:10</td><td>2.8 ft</td><td>22:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Dec 22</td><td>17:00</td><td>2.8 ft</td><td>23:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Dec 23</td><td>17:50</td><td>3.0 ft</td><td>00:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Dec 24</td><td>18:40</td><td>3.2 ft</td><td>00:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Dec 25</td><td>19:30</td><td>3.6 ft</td><td>01:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Dec 26</td><td>20:20</td><td>4.0 ft</td><td>02:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Dec 27</td><td>21:10</td><td>4.3 ft</td><td>03:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Dec 28</td><td>22:00</td><td>4.5 ft</td><td>04:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Dec 29</td><td>22:50</td><td>4.6 ft</td><td>05:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 30</td><td>23:40</td><td>4.5 ft</td><td>05:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Mon Dec 31</td><td>00:30</td><td>4.3 ft</td><td>06:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jan 01</td><td>01:20</td><td>4.0 ft</td><td>07:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Jan 02</td><td>02:10</td><td>3.6 ft</td><td>08:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Jan 03</td><td>03:00</td><td>3.2 ft</td><td>09:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Jan 04</td><td>03:50</td><td>2.9 ft</td><td>10:02</td><td>1.6 ft</td><td></td></tr>
    </tbody>
  </table>
</div>
</main>
<script>
document.getElementById(''f'').oninput=e=>{const v=e.target.value.toLowerCase();document.querySelectorAll(''#t tbody tr'').forEach(r=>r.style.display=r.textContent.toLowerCase().includes(v)?'''':''none'')};
</script>
</body>
</html>
', 114616, 4, 1, '2026-11-30T15:31:00+00:00', '2026-11-30T15:31:00+00:00');
insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ('db8e9276-cb14-5e6a-9fe4-634a8f22c10e', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '1177d58f-d30a-5cd2-bc4a-2e50f5b98eb6', 'Harbor Almanac', 'file', 'almanac.html', 'html', '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Harbor Almanac</title>
<style>
  :root { --accent: #9333ea; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }
  * { box-sizing: border-box; }
  body { margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }
  main { max-width: 760px; margin: 0 auto; padding: 40px 24px; }
  h1 { font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }
  .sub { color: var(--mute); margin: 0 0 24px; }
  .card { background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }
  button { font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }
  button.ghost { background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }
  input, select { font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }
  table { width: 100%; border-collapse: collapse; font-variant-numeric: tabular-nums; }
  th, td { padding: 8px 14px; text-align: left; border-bottom: 1px solid #edf1f4; }
  thead th { position: sticky; top: 0; background: var(--accent); color: #fff; }
  tbody tr:nth-child(even) { background: #f8fafb; }
</style>
</head>
<body>
<main>
<h1>Harbor Almanac</h1>
<p class="sub">High and low water for the coming year. Type to filter by date.</p>
<input id="f" placeholder="Filter, e.g. Mar or Sat" style="margin-bottom:16px">
<div class="card" style="padding:0;overflow:hidden">
  <table id="t">
    <thead><tr><th>Day</th><th>High</th><th>Height</th><th>Low</th><th>Height</th><th>Moon</th></tr></thead>
    <tbody>
      <tr><td>Fri Jan 01</td><td>00:00</td><td>4.6 ft</td><td>06:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Sat Jan 02</td><td>00:50</td><td>4.5 ft</td><td>07:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 03</td><td>01:40</td><td>4.3 ft</td><td>07:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Jan 04</td><td>02:30</td><td>4.0 ft</td><td>08:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Jan 05</td><td>03:20</td><td>3.6 ft</td><td>09:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Jan 06</td><td>04:10</td><td>3.2 ft</td><td>10:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Jan 07</td><td>05:00</td><td>3.0 ft</td><td>11:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jan 08</td><td>05:50</td><td>2.8 ft</td><td>12:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 09</td><td>06:40</td><td>2.8 ft</td><td>12:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jan 10</td><td>07:30</td><td>3.0 ft</td><td>13:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 11</td><td>08:20</td><td>3.3 ft</td><td>14:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Jan 12</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Jan 13</td><td>10:00</td><td>4.0 ft</td><td>16:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Jan 14</td><td>10:50</td><td>4.4 ft</td><td>17:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 15</td><td>11:40</td><td>4.6 ft</td><td>17:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Sat Jan 16</td><td>12:30</td><td>4.6 ft</td><td>18:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 17</td><td>13:20</td><td>4.5 ft</td><td>19:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jan 18</td><td>14:10</td><td>4.2 ft</td><td>20:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jan 19</td><td>15:00</td><td>3.9 ft</td><td>21:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Jan 20</td><td>15:50</td><td>3.5 ft</td><td>22:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jan 21</td><td>16:40</td><td>3.2 ft</td><td>22:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jan 22</td><td>17:30</td><td>2.9 ft</td><td>23:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jan 23</td><td>18:20</td><td>2.8 ft</td><td>00:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jan 24</td><td>19:10</td><td>2.9 ft</td><td>01:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 25</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jan 26</td><td>20:50</td><td>3.4 ft</td><td>03:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jan 27</td><td>21:40</td><td>3.8 ft</td><td>03:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jan 28</td><td>22:30</td><td>4.1 ft</td><td>04:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jan 29</td><td>23:20</td><td>4.4 ft</td><td>05:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 30</td><td>00:10</td><td>4.6 ft</td><td>06:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 31</td><td>01:00</td><td>4.6 ft</td><td>07:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Mon Feb 01</td><td>01:50</td><td>4.4 ft</td><td>08:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Feb 02</td><td>02:40</td><td>4.2 ft</td><td>08:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Feb 03</td><td>03:30</td><td>3.8 ft</td><td>09:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Feb 04</td><td>04:20</td><td>3.4 ft</td><td>10:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Feb 05</td><td>05:10</td><td>3.1 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Feb 06</td><td>06:00</td><td>2.9 ft</td><td>12:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Feb 07</td><td>06:50</td><td>2.8 ft</td><td>13:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 08</td><td>07:40</td><td>2.9 ft</td><td>13:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Feb 09</td><td>08:30</td><td>3.1 ft</td><td>14:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Feb 10</td><td>09:20</td><td>3.5 ft</td><td>15:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Feb 11</td><td>10:10</td><td>3.8 ft</td><td>16:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Feb 12</td><td>11:00</td><td>4.2 ft</td><td>17:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Feb 13</td><td>11:50</td><td>4.5 ft</td><td>18:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Feb 14</td><td>12:40</td><td>4.6 ft</td><td>18:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Mon Feb 15</td><td>13:30</td><td>4.6 ft</td><td>19:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Feb 16</td><td>14:20</td><td>4.4 ft</td><td>20:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Feb 17</td><td>15:10</td><td>4.1 ft</td><td>21:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Feb 18</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Feb 19</td><td>16:50</td><td>3.3 ft</td><td>23:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Feb 20</td><td>17:40</td><td>3.0 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Feb 21</td><td>18:30</td><td>2.8 ft</td><td>00:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 22</td><td>19:20</td><td>2.8 ft</td><td>01:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Feb 23</td><td>20:10</td><td>2.9 ft</td><td>02:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Feb 24</td><td>21:00</td><td>3.2 ft</td><td>03:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Feb 25</td><td>21:50</td><td>3.6 ft</td><td>04:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Feb 26</td><td>22:40</td><td>3.9 ft</td><td>04:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Feb 27</td><td>23:30</td><td>4.3 ft</td><td>05:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Feb 28</td><td>00:20</td><td>4.5 ft</td><td>06:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Mar 01</td><td>01:10</td><td>4.6 ft</td><td>07:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 02</td><td>02:00</td><td>4.5 ft</td><td>08:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Wed Mar 03</td><td>02:50</td><td>4.3 ft</td><td>09:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Mar 04</td><td>03:40</td><td>4.0 ft</td><td>09:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Mar 05</td><td>04:30</td><td>3.6 ft</td><td>10:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Mar 06</td><td>05:20</td><td>3.3 ft</td><td>11:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Mar 07</td><td>06:10</td><td>3.0 ft</td><td>12:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Mar 08</td><td>07:00</td><td>2.8 ft</td><td>13:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 09</td><td>07:50</td><td>2.8 ft</td><td>14:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Mar 10</td><td>08:40</td><td>3.0 ft</td><td>14:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Mar 11</td><td>09:30</td><td>3.3 ft</td><td>15:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Mar 12</td><td>10:20</td><td>3.6 ft</td><td>16:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Mar 13</td><td>11:10</td><td>4.0 ft</td><td>17:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Mar 14</td><td>12:00</td><td>4.3 ft</td><td>18:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Mar 15</td><td>12:50</td><td>4.5 ft</td><td>19:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 16</td><td>13:40</td><td>4.6 ft</td><td>19:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Wed Mar 17</td><td>14:30</td><td>4.5 ft</td><td>20:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 18</td><td>15:20</td><td>4.2 ft</td><td>21:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Mar 19</td><td>16:10</td><td>3.9 ft</td><td>22:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Mar 20</td><td>17:00</td><td>3.5 ft</td><td>23:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Mar 21</td><td>17:50</td><td>3.2 ft</td><td>00:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Mar 22</td><td>18:40</td><td>2.9 ft</td><td>00:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 23</td><td>19:30</td><td>2.8 ft</td><td>01:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Mar 24</td><td>20:20</td><td>2.8 ft</td><td>02:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 25</td><td>21:10</td><td>3.0 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Mar 26</td><td>22:00</td><td>3.4 ft</td><td>04:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Mar 27</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Mar 28</td><td>23:40</td><td>4.1 ft</td><td>05:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Mar 29</td><td>00:30</td><td>4.4 ft</td><td>06:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 30</td><td>01:20</td><td>4.6 ft</td><td>07:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Mar 31</td><td>02:10</td><td>4.6 ft</td><td>08:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 01</td><td>03:00</td><td>4.4 ft</td><td>09:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Fri Apr 02</td><td>03:50</td><td>4.2 ft</td><td>10:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Apr 03</td><td>04:40</td><td>3.8 ft</td><td>10:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Apr 04</td><td>05:30</td><td>3.4 ft</td><td>11:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Apr 05</td><td>06:20</td><td>3.1 ft</td><td>12:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Apr 06</td><td>07:10</td><td>2.9 ft</td><td>13:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Apr 07</td><td>08:00</td><td>2.8 ft</td><td>14:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 08</td><td>08:50</td><td>2.9 ft</td><td>15:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Apr 09</td><td>09:40</td><td>3.1 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Apr 10</td><td>10:30</td><td>3.4 ft</td><td>16:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Apr 11</td><td>11:20</td><td>3.8 ft</td><td>17:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Apr 12</td><td>12:10</td><td>4.2 ft</td><td>18:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Apr 13</td><td>13:00</td><td>4.4 ft</td><td>19:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Apr 14</td><td>13:50</td><td>4.6 ft</td><td>20:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 15</td><td>14:40</td><td>4.6 ft</td><td>20:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Fri Apr 16</td><td>15:30</td><td>4.4 ft</td><td>21:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Apr 17</td><td>16:20</td><td>4.1 ft</td><td>22:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Apr 18</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Apr 19</td><td>18:00</td><td>3.4 ft</td><td>00:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Apr 20</td><td>18:50</td><td>3.0 ft</td><td>01:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Apr 21</td><td>19:40</td><td>2.8 ft</td><td>01:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 22</td><td>20:30</td><td>2.8 ft</td><td>02:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Apr 23</td><td>21:20</td><td>2.9 ft</td><td>03:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Apr 24</td><td>22:10</td><td>3.2 ft</td><td>04:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Apr 25</td><td>23:00</td><td>3.5 ft</td><td>05:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Apr 26</td><td>23:50</td><td>3.9 ft</td><td>06:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Apr 27</td><td>00:40</td><td>4.2 ft</td><td>06:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Apr 28</td><td>01:30</td><td>4.5 ft</td><td>07:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 29</td><td>02:20</td><td>4.6 ft</td><td>08:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Apr 30</td><td>03:10</td><td>4.5 ft</td><td>09:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 01</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Sun May 02</td><td>04:50</td><td>4.0 ft</td><td>11:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon May 03</td><td>05:40</td><td>3.6 ft</td><td>11:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue May 04</td><td>06:30</td><td>3.3 ft</td><td>12:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed May 05</td><td>07:20</td><td>3.0 ft</td><td>13:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu May 06</td><td>08:10</td><td>2.8 ft</td><td>14:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri May 07</td><td>09:00</td><td>2.8 ft</td><td>15:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat May 08</td><td>09:50</td><td>3.0 ft</td><td>16:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun May 09</td><td>10:40</td><td>3.2 ft</td><td>16:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon May 10</td><td>11:30</td><td>3.6 ft</td><td>17:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue May 11</td><td>12:20</td><td>4.0 ft</td><td>18:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed May 12</td><td>13:10</td><td>4.3 ft</td><td>19:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu May 13</td><td>14:00</td><td>4.5 ft</td><td>20:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri May 14</td><td>14:50</td><td>4.6 ft</td><td>21:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 15</td><td>15:40</td><td>4.5 ft</td><td>21:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Sun May 16</td><td>16:30</td><td>4.3 ft</td><td>22:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon May 17</td><td>17:20</td><td>3.9 ft</td><td>23:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue May 18</td><td>18:10</td><td>3.6 ft</td><td>00:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed May 19</td><td>19:00</td><td>3.2 ft</td><td>01:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu May 20</td><td>19:50</td><td>2.9 ft</td><td>02:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri May 21</td><td>20:40</td><td>2.8 ft</td><td>02:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat May 22</td><td>21:30</td><td>2.8 ft</td><td>03:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun May 23</td><td>22:20</td><td>3.0 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon May 24</td><td>23:10</td><td>3.3 ft</td><td>05:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue May 25</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed May 26</td><td>00:50</td><td>4.1 ft</td><td>07:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu May 27</td><td>01:40</td><td>4.4 ft</td><td>07:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri May 28</td><td>02:30</td><td>4.6 ft</td><td>08:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat May 29</td><td>03:20</td><td>4.6 ft</td><td>09:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun May 30</td><td>04:10</td><td>4.5 ft</td><td>10:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon May 31</td><td>05:00</td><td>4.2 ft</td><td>11:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Tue Jun 01</td><td>05:50</td><td>3.8 ft</td><td>12:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Jun 02</td><td>06:40</td><td>3.5 ft</td><td>12:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jun 03</td><td>07:30</td><td>3.1 ft</td><td>13:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jun 04</td><td>08:20</td><td>2.9 ft</td><td>14:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jun 05</td><td>09:10</td><td>2.8 ft</td><td>15:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 06</td><td>10:00</td><td>2.9 ft</td><td>16:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 07</td><td>10:50</td><td>3.1 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jun 08</td><td>11:40</td><td>3.4 ft</td><td>17:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jun 09</td><td>12:30</td><td>3.8 ft</td><td>18:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jun 10</td><td>13:20</td><td>4.1 ft</td><td>19:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jun 11</td><td>14:10</td><td>4.4 ft</td><td>20:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 12</td><td>15:00</td><td>4.6 ft</td><td>21:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 13</td><td>15:50</td><td>4.6 ft</td><td>22:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 14</td><td>16:40</td><td>4.4 ft</td><td>22:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Tue Jun 15</td><td>17:30</td><td>4.1 ft</td><td>23:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jun 16</td><td>18:20</td><td>3.8 ft</td><td>00:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Jun 17</td><td>19:10</td><td>3.4 ft</td><td>01:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Jun 18</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Jun 19</td><td>20:50</td><td>2.9 ft</td><td>03:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 20</td><td>21:40</td><td>2.8 ft</td><td>03:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jun 21</td><td>22:30</td><td>2.9 ft</td><td>04:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 22</td><td>23:20</td><td>3.1 ft</td><td>05:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Jun 23</td><td>00:10</td><td>3.5 ft</td><td>06:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jun 24</td><td>01:00</td><td>3.9 ft</td><td>07:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jun 25</td><td>01:50</td><td>4.2 ft</td><td>08:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Jun 26</td><td>02:40</td><td>4.5 ft</td><td>08:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 27</td><td>03:30</td><td>4.6 ft</td><td>09:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jun 28</td><td>04:20</td><td>4.6 ft</td><td>10:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 29</td><td>05:10</td><td>4.4 ft</td><td>11:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Jun 30</td><td>06:00</td><td>4.0 ft</td><td>12:12</td><td>0.9 ft</td><td>🌑</td></tr>
      <tr><td>Thu Jul 01</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Jul 02</td><td>07:40</td><td>3.3 ft</td><td>13:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Jul 03</td><td>08:30</td><td>3.0 ft</td><td>14:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 04</td><td>09:20</td><td>2.8 ft</td><td>15:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 05</td><td>10:10</td><td>2.8 ft</td><td>16:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 06</td><td>11:00</td><td>2.9 ft</td><td>17:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 07</td><td>11:50</td><td>3.2 ft</td><td>18:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Jul 08</td><td>12:40</td><td>3.6 ft</td><td>18:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Jul 09</td><td>13:30</td><td>4.0 ft</td><td>19:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Jul 10</td><td>14:20</td><td>4.3 ft</td><td>20:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jul 11</td><td>15:10</td><td>4.5 ft</td><td>21:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 12</td><td>16:00</td><td>4.6 ft</td><td>22:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jul 13</td><td>16:50</td><td>4.5 ft</td><td>23:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 14</td><td>17:40</td><td>4.3 ft</td><td>23:52</td><td>0.8 ft</td><td>🌕</td></tr>
      <tr><td>Thu Jul 15</td><td>18:30</td><td>4.0 ft</td><td>00:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jul 16</td><td>19:20</td><td>3.6 ft</td><td>01:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Jul 17</td><td>20:10</td><td>3.2 ft</td><td>02:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Jul 18</td><td>21:00</td><td>3.0 ft</td><td>03:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 19</td><td>21:50</td><td>2.8 ft</td><td>04:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 20</td><td>22:40</td><td>2.8 ft</td><td>04:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jul 21</td><td>23:30</td><td>3.0 ft</td><td>05:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jul 22</td><td>00:20</td><td>3.3 ft</td><td>06:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Jul 23</td><td>01:10</td><td>3.7 ft</td><td>07:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Jul 24</td><td>02:00</td><td>4.0 ft</td><td>08:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Jul 25</td><td>02:50</td><td>4.4 ft</td><td>09:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 26</td><td>03:40</td><td>4.6 ft</td><td>09:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jul 27</td><td>04:30</td><td>4.6 ft</td><td>10:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jul 28</td><td>05:20</td><td>4.5 ft</td><td>11:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jul 29</td><td>06:10</td><td>4.2 ft</td><td>12:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Jul 30</td><td>07:00</td><td>3.9 ft</td><td>13:12</td><td>1.0 ft</td><td>🌑</td></tr>
      <tr><td>Sat Jul 31</td><td>07:50</td><td>3.5 ft</td><td>14:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Aug 01</td><td>08:40</td><td>3.2 ft</td><td>14:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Aug 02</td><td>09:30</td><td>2.9 ft</td><td>15:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 03</td><td>10:20</td><td>2.8 ft</td><td>16:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 04</td><td>11:10</td><td>2.9 ft</td><td>17:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 05</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Aug 06</td><td>12:50</td><td>3.4 ft</td><td>19:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Aug 07</td><td>13:40</td><td>3.8 ft</td><td>19:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Aug 08</td><td>14:30</td><td>4.1 ft</td><td>20:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Aug 09</td><td>15:20</td><td>4.4 ft</td><td>21:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Aug 10</td><td>16:10</td><td>4.6 ft</td><td>22:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 11</td><td>17:00</td><td>4.6 ft</td><td>23:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 12</td><td>17:50</td><td>4.4 ft</td><td>00:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Aug 13</td><td>18:40</td><td>4.2 ft</td><td>00:52</td><td>0.9 ft</td><td>🌕</td></tr>
      <tr><td>Sat Aug 14</td><td>19:30</td><td>3.8 ft</td><td>01:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Aug 15</td><td>20:20</td><td>3.4 ft</td><td>02:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Aug 16</td><td>21:10</td><td>3.1 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Aug 17</td><td>22:00</td><td>2.9 ft</td><td>04:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 18</td><td>22:50</td><td>2.8 ft</td><td>05:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Aug 19</td><td>23:40</td><td>2.9 ft</td><td>05:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 20</td><td>00:30</td><td>3.1 ft</td><td>06:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Aug 21</td><td>01:20</td><td>3.5 ft</td><td>07:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Aug 22</td><td>02:10</td><td>3.8 ft</td><td>08:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Aug 23</td><td>03:00</td><td>4.2 ft</td><td>09:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Aug 24</td><td>03:50</td><td>4.5 ft</td><td>10:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 25</td><td>04:40</td><td>4.6 ft</td><td>10:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Aug 26</td><td>05:30</td><td>4.6 ft</td><td>11:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 27</td><td>06:20</td><td>4.4 ft</td><td>12:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Aug 28</td><td>07:10</td><td>4.1 ft</td><td>13:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Aug 29</td><td>08:00</td><td>3.7 ft</td><td>14:12</td><td>1.1 ft</td><td>🌑</td></tr>
      <tr><td>Mon Aug 30</td><td>08:50</td><td>3.3 ft</td><td>15:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Aug 31</td><td>09:40</td><td>3.0 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Sep 01</td><td>10:30</td><td>2.8 ft</td><td>16:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 02</td><td>11:20</td><td>2.8 ft</td><td>17:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 03</td><td>12:10</td><td>2.9 ft</td><td>18:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 04</td><td>13:00</td><td>3.2 ft</td><td>19:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Sep 05</td><td>13:50</td><td>3.5 ft</td><td>20:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Sep 06</td><td>14:40</td><td>3.9 ft</td><td>20:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Sep 07</td><td>15:30</td><td>4.3 ft</td><td>21:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Sep 08</td><td>16:20</td><td>4.5 ft</td><td>22:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 09</td><td>17:10</td><td>4.6 ft</td><td>23:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 10</td><td>18:00</td><td>4.5 ft</td><td>00:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 11</td><td>18:50</td><td>4.3 ft</td><td>01:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Sep 12</td><td>19:40</td><td>4.0 ft</td><td>01:52</td><td>1.0 ft</td><td>🌕</td></tr>
      <tr><td>Mon Sep 13</td><td>20:30</td><td>3.6 ft</td><td>02:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Sep 14</td><td>21:20</td><td>3.3 ft</td><td>03:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Sep 15</td><td>22:10</td><td>3.0 ft</td><td>04:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Sep 16</td><td>23:00</td><td>2.8 ft</td><td>05:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 17</td><td>23:50</td><td>2.8 ft</td><td>06:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Sep 18</td><td>00:40</td><td>3.0 ft</td><td>06:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Sep 19</td><td>01:30</td><td>3.3 ft</td><td>07:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Sep 20</td><td>02:20</td><td>3.6 ft</td><td>08:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Sep 21</td><td>03:10</td><td>4.0 ft</td><td>09:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Sep 22</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Sep 23</td><td>04:50</td><td>4.5 ft</td><td>11:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 24</td><td>05:40</td><td>4.6 ft</td><td>11:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Sep 25</td><td>06:30</td><td>4.5 ft</td><td>12:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Sep 26</td><td>07:20</td><td>4.3 ft</td><td>13:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Sep 27</td><td>08:10</td><td>3.9 ft</td><td>14:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Sep 28</td><td>09:00</td><td>3.5 ft</td><td>15:12</td><td>1.2 ft</td><td>🌑</td></tr>
      <tr><td>Wed Sep 29</td><td>09:50</td><td>3.2 ft</td><td>16:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Sep 30</td><td>10:40</td><td>2.9 ft</td><td>16:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 01</td><td>11:30</td><td>2.8 ft</td><td>17:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 02</td><td>12:20</td><td>2.8 ft</td><td>18:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 03</td><td>13:10</td><td>3.0 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Oct 04</td><td>14:00</td><td>3.4 ft</td><td>20:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Oct 05</td><td>14:50</td><td>3.7 ft</td><td>21:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Oct 06</td><td>15:40</td><td>4.1 ft</td><td>21:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Oct 07</td><td>16:30</td><td>4.4 ft</td><td>22:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Oct 08</td><td>17:20</td><td>4.6 ft</td><td>23:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 09</td><td>18:10</td><td>4.6 ft</td><td>00:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Oct 10</td><td>19:00</td><td>4.5 ft</td><td>01:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Oct 11</td><td>19:50</td><td>4.2 ft</td><td>02:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Oct 12</td><td>20:40</td><td>3.8 ft</td><td>02:52</td><td>1.1 ft</td><td>🌕</td></tr>
      <tr><td>Wed Oct 13</td><td>21:30</td><td>3.4 ft</td><td>03:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Oct 14</td><td>22:20</td><td>3.1 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Oct 15</td><td>23:10</td><td>2.9 ft</td><td>05:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 16</td><td>00:00</td><td>2.8 ft</td><td>06:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 17</td><td>00:50</td><td>2.9 ft</td><td>07:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Oct 18</td><td>01:40</td><td>3.1 ft</td><td>07:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Oct 19</td><td>02:30</td><td>3.4 ft</td><td>08:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Oct 20</td><td>03:20</td><td>3.8 ft</td><td>09:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Oct 21</td><td>04:10</td><td>4.2 ft</td><td>10:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Oct 22</td><td>05:00</td><td>4.4 ft</td><td>11:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 23</td><td>05:50</td><td>4.6 ft</td><td>12:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Oct 24</td><td>06:40</td><td>4.6 ft</td><td>12:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Oct 25</td><td>07:30</td><td>4.4 ft</td><td>13:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Oct 26</td><td>08:20</td><td>4.1 ft</td><td>14:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Oct 27</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Oct 28</td><td>10:00</td><td>3.4 ft</td><td>16:12</td><td>1.3 ft</td><td>🌑</td></tr>
      <tr><td>Fri Oct 29</td><td>10:50</td><td>3.0 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Oct 30</td><td>11:40</td><td>2.8 ft</td><td>17:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 31</td><td>12:30</td><td>2.8 ft</td><td>18:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 01</td><td>13:20</td><td>2.9 ft</td><td>19:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 02</td><td>14:10</td><td>3.2 ft</td><td>20:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Nov 03</td><td>15:00</td><td>3.5 ft</td><td>21:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Nov 04</td><td>15:50</td><td>3.9 ft</td><td>22:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Nov 05</td><td>16:40</td><td>4.2 ft</td><td>22:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Nov 06</td><td>17:30</td><td>4.5 ft</td><td>23:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Nov 07</td><td>18:20</td><td>4.6 ft</td><td>00:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 08</td><td>19:10</td><td>4.5 ft</td><td>01:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 09</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Nov 10</td><td>20:50</td><td>4.0 ft</td><td>03:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Nov 11</td><td>21:40</td><td>3.6 ft</td><td>03:52</td><td>1.2 ft</td><td>🌕</td></tr>
      <tr><td>Fri Nov 12</td><td>22:30</td><td>3.3 ft</td><td>04:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Nov 13</td><td>23:20</td><td>3.0 ft</td><td>05:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 14</td><td>00:10</td><td>2.8 ft</td><td>06:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 15</td><td>01:00</td><td>2.8 ft</td><td>07:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Nov 16</td><td>01:50</td><td>3.0 ft</td><td>08:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Nov 17</td><td>02:40</td><td>3.2 ft</td><td>08:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Nov 18</td><td>03:30</td><td>3.6 ft</td><td>09:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Nov 19</td><td>04:20</td><td>4.0 ft</td><td>10:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Nov 20</td><td>05:10</td><td>4.3 ft</td><td>11:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Nov 21</td><td>06:00</td><td>4.5 ft</td><td>12:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 22</td><td>06:50</td><td>4.6 ft</td><td>13:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Nov 23</td><td>07:40</td><td>4.5 ft</td><td>13:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Nov 24</td><td>08:30</td><td>4.3 ft</td><td>14:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Nov 25</td><td>09:20</td><td>3.9 ft</td><td>15:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Nov 26</td><td>10:10</td><td>3.6 ft</td><td>16:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Nov 27</td><td>11:00</td><td>3.2 ft</td><td>17:12</td><td>1.4 ft</td><td>🌑</td></tr>
      <tr><td>Sun Nov 28</td><td>11:50</td><td>2.9 ft</td><td>18:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 29</td><td>12:40</td><td>2.8 ft</td><td>18:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Nov 30</td><td>13:30</td><td>2.8 ft</td><td>19:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 01</td><td>14:20</td><td>3.0 ft</td><td>20:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Dec 02</td><td>15:10</td><td>3.3 ft</td><td>21:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Dec 03</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Dec 04</td><td>16:50</td><td>4.1 ft</td><td>23:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Dec 05</td><td>17:40</td><td>4.4 ft</td><td>23:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Dec 06</td><td>18:30</td><td>4.6 ft</td><td>00:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 07</td><td>19:20</td><td>4.6 ft</td><td>01:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 08</td><td>20:10</td><td>4.5 ft</td><td>02:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Dec 09</td><td>21:00</td><td>4.2 ft</td><td>03:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Dec 10</td><td>21:50</td><td>3.9 ft</td><td>04:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Dec 11</td><td>22:40</td><td>3.5 ft</td><td>04:52</td><td>1.3 ft</td><td>🌕</td></tr>
      <tr><td>Sun Dec 12</td><td>23:30</td><td>3.1 ft</td><td>05:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Dec 13</td><td>00:20</td><td>2.9 ft</td><td>06:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 14</td><td>01:10</td><td>2.8 ft</td><td>07:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 15</td><td>02:00</td><td>2.9 ft</td><td>08:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Dec 16</td><td>02:50</td><td>3.1 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Dec 17</td><td>03:40</td><td>3.4 ft</td><td>09:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Dec 18</td><td>04:30</td><td>3.8 ft</td><td>10:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Dec 19</td><td>05:20</td><td>4.1 ft</td><td>11:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Dec 20</td><td>06:10</td><td>4.4 ft</td><td>12:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Dec 21</td><td>07:00</td><td>4.6 ft</td><td>13:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 22</td><td>07:50</td><td>4.6 ft</td><td>14:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Dec 23</td><td>08:40</td><td>4.4 ft</td><td>14:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Dec 24</td><td>09:30</td><td>4.1 ft</td><td>15:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Dec 25</td><td>10:20</td><td>3.8 ft</td><td>16:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Dec 26</td><td>11:10</td><td>3.4 ft</td><td>17:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Dec 27</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td>🌑</td></tr>
      <tr><td>Tue Dec 28</td><td>12:50</td><td>2.9 ft</td><td>19:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 29</td><td>13:40</td><td>2.8 ft</td><td>19:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Dec 30</td><td>14:30</td><td>2.9 ft</td><td>20:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Dec 31</td><td>15:20</td><td>3.1 ft</td><td>21:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Jan 01</td><td>16:10</td><td>3.5 ft</td><td>22:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Jan 02</td><td>17:00</td><td>3.9 ft</td><td>23:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jan 03</td><td>17:50</td><td>4.2 ft</td><td>00:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jan 04</td><td>18:40</td><td>4.5 ft</td><td>00:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Jan 05</td><td>19:30</td><td>4.6 ft</td><td>01:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jan 06</td><td>20:20</td><td>4.6 ft</td><td>02:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jan 07</td><td>21:10</td><td>4.4 ft</td><td>03:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 08</td><td>22:00</td><td>4.1 ft</td><td>04:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Jan 09</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Jan 10</td><td>23:40</td><td>3.3 ft</td><td>05:52</td><td>1.4 ft</td><td>🌕</td></tr>
      <tr><td>Tue Jan 11</td><td>00:30</td><td>3.0 ft</td><td>06:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jan 12</td><td>01:20</td><td>2.8 ft</td><td>07:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Jan 13</td><td>02:10</td><td>2.8 ft</td><td>08:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 14</td><td>03:00</td><td>2.9 ft</td><td>09:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jan 15</td><td>03:50</td><td>3.2 ft</td><td>10:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Jan 16</td><td>04:40</td><td>3.6 ft</td><td>10:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Jan 17</td><td>05:30</td><td>4.0 ft</td><td>11:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Jan 18</td><td>06:20</td><td>4.3 ft</td><td>12:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Jan 19</td><td>07:10</td><td>4.5 ft</td><td>13:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jan 20</td><td>08:00</td><td>4.6 ft</td><td>14:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jan 21</td><td>08:50</td><td>4.5 ft</td><td>15:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Jan 22</td><td>09:40</td><td>4.3 ft</td><td>15:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jan 23</td><td>10:30</td><td>4.0 ft</td><td>16:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jan 24</td><td>11:20</td><td>3.6 ft</td><td>17:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Jan 25</td><td>12:10</td><td>3.2 ft</td><td>18:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Jan 26</td><td>13:00</td><td>3.0 ft</td><td>19:12</td><td>1.6 ft</td><td>🌑</td></tr>
      <tr><td>Thu Jan 27</td><td>13:50</td><td>2.8 ft</td><td>20:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 28</td><td>14:40</td><td>2.8 ft</td><td>20:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jan 29</td><td>15:30</td><td>3.0 ft</td><td>21:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jan 30</td><td>16:20</td><td>3.3 ft</td><td>22:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Jan 31</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Feb 01</td><td>18:00</td><td>4.0 ft</td><td>00:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Feb 02</td><td>18:50</td><td>4.4 ft</td><td>01:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Feb 03</td><td>19:40</td><td>4.5 ft</td><td>01:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 04</td><td>20:30</td><td>4.6 ft</td><td>02:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Feb 05</td><td>21:20</td><td>4.5 ft</td><td>03:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Feb 06</td><td>22:10</td><td>4.2 ft</td><td>04:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Feb 07</td><td>23:00</td><td>3.9 ft</td><td>05:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Feb 08</td><td>23:50</td><td>3.5 ft</td><td>06:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Feb 09</td><td>00:40</td><td>3.2 ft</td><td>06:52</td><td>1.5 ft</td><td>🌕</td></tr>
      <tr><td>Thu Feb 10</td><td>01:30</td><td>2.9 ft</td><td>07:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 11</td><td>02:20</td><td>2.8 ft</td><td>08:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Feb 12</td><td>03:10</td><td>2.9 ft</td><td>09:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Feb 13</td><td>04:00</td><td>3.1 ft</td><td>10:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Feb 14</td><td>04:50</td><td>3.4 ft</td><td>11:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Feb 15</td><td>05:40</td><td>3.8 ft</td><td>11:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Feb 16</td><td>06:30</td><td>4.1 ft</td><td>12:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Feb 17</td><td>07:20</td><td>4.4 ft</td><td>13:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Feb 18</td><td>08:10</td><td>4.6 ft</td><td>14:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Feb 19</td><td>09:00</td><td>4.6 ft</td><td>15:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Feb 20</td><td>09:50</td><td>4.4 ft</td><td>16:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Feb 21</td><td>10:40</td><td>4.2 ft</td><td>16:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Feb 22</td><td>11:30</td><td>3.8 ft</td><td>17:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Feb 23</td><td>12:20</td><td>3.4 ft</td><td>18:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Feb 24</td><td>13:10</td><td>3.1 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Feb 25</td><td>14:00</td><td>2.9 ft</td><td>20:12</td><td>1.6 ft</td><td>🌑</td></tr>
      <tr><td>Sat Feb 26</td><td>14:50</td><td>2.8 ft</td><td>21:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Feb 27</td><td>15:40</td><td>2.9 ft</td><td>21:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Feb 28</td><td>16:30</td><td>3.1 ft</td><td>22:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Feb 29</td><td>17:20</td><td>3.5 ft</td><td>23:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Mar 01</td><td>18:10</td><td>3.8 ft</td><td>00:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Mar 02</td><td>19:00</td><td>4.2 ft</td><td>01:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Mar 03</td><td>19:50</td><td>4.5 ft</td><td>02:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Mar 04</td><td>20:40</td><td>4.6 ft</td><td>02:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Mar 05</td><td>21:30</td><td>4.6 ft</td><td>03:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Mar 06</td><td>22:20</td><td>4.4 ft</td><td>04:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 07</td><td>23:10</td><td>4.1 ft</td><td>05:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Mar 08</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Thu Mar 09</td><td>00:50</td><td>3.3 ft</td><td>07:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Mar 10</td><td>01:40</td><td>3.0 ft</td><td>07:52</td><td>1.5 ft</td><td>🌕</td></tr>
      <tr><td>Sat Mar 11</td><td>02:30</td><td>2.8 ft</td><td>08:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Mar 12</td><td>03:20</td><td>2.8 ft</td><td>09:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Mar 13</td><td>04:10</td><td>2.9 ft</td><td>10:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 14</td><td>05:00</td><td>3.2 ft</td><td>11:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Mar 15</td><td>05:50</td><td>3.5 ft</td><td>12:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Mar 16</td><td>06:40</td><td>3.9 ft</td><td>12:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Mar 17</td><td>07:30</td><td>4.3 ft</td><td>13:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Mar 18</td><td>08:20</td><td>4.5 ft</td><td>14:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Mar 19</td><td>09:10</td><td>4.6 ft</td><td>15:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Mar 20</td><td>10:00</td><td>4.5 ft</td><td>16:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Mar 21</td><td>10:50</td><td>4.3 ft</td><td>17:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Mar 22</td><td>11:40</td><td>4.0 ft</td><td>17:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Mar 23</td><td>12:30</td><td>3.6 ft</td><td>18:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Mar 24</td><td>13:20</td><td>3.3 ft</td><td>19:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Mar 25</td><td>14:10</td><td>3.0 ft</td><td>20:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Mar 26</td><td>15:00</td><td>2.8 ft</td><td>21:12</td><td>1.7 ft</td><td>🌑</td></tr>
      <tr><td>Mon Mar 27</td><td>15:50</td><td>2.8 ft</td><td>22:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Mar 28</td><td>16:40</td><td>3.0 ft</td><td>22:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Mar 29</td><td>17:30</td><td>3.3 ft</td><td>23:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Mar 30</td><td>18:20</td><td>3.6 ft</td><td>00:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Mar 31</td><td>19:10</td><td>4.0 ft</td><td>01:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Apr 01</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Apr 02</td><td>20:50</td><td>4.5 ft</td><td>03:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Apr 03</td><td>21:40</td><td>4.6 ft</td><td>03:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Apr 04</td><td>22:30</td><td>4.5 ft</td><td>04:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Apr 05</td><td>23:20</td><td>4.3 ft</td><td>05:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Apr 06</td><td>00:10</td><td>3.9 ft</td><td>06:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Apr 07</td><td>01:00</td><td>3.5 ft</td><td>07:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Apr 08</td><td>01:50</td><td>3.2 ft</td><td>08:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Apr 09</td><td>02:40</td><td>2.9 ft</td><td>08:52</td><td>1.6 ft</td><td>🌕</td></tr>
      <tr><td>Mon Apr 10</td><td>03:30</td><td>2.8 ft</td><td>09:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Apr 11</td><td>04:20</td><td>2.8 ft</td><td>10:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Apr 12</td><td>05:10</td><td>3.0 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Apr 13</td><td>06:00</td><td>3.3 ft</td><td>12:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Apr 14</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Apr 15</td><td>07:40</td><td>4.1 ft</td><td>13:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Apr 16</td><td>08:30</td><td>4.4 ft</td><td>14:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Apr 17</td><td>09:20</td><td>4.6 ft</td><td>15:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Apr 18</td><td>10:10</td><td>4.6 ft</td><td>16:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Apr 19</td><td>11:00</td><td>4.5 ft</td><td>17:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Apr 20</td><td>11:50</td><td>4.2 ft</td><td>18:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Apr 21</td><td>12:40</td><td>3.8 ft</td><td>18:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Apr 22</td><td>13:30</td><td>3.4 ft</td><td>19:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Apr 23</td><td>14:20</td><td>3.1 ft</td><td>20:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Apr 24</td><td>15:10</td><td>2.9 ft</td><td>21:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Apr 25</td><td>16:00</td><td>2.8 ft</td><td>22:12</td><td>1.7 ft</td><td>🌑</td></tr>
      <tr><td>Wed Apr 26</td><td>16:50</td><td>2.9 ft</td><td>23:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Apr 27</td><td>17:40</td><td>3.1 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Apr 28</td><td>18:30</td><td>3.4 ft</td><td>00:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Apr 29</td><td>19:20</td><td>3.8 ft</td><td>01:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Apr 30</td><td>20:10</td><td>4.2 ft</td><td>02:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon May 01</td><td>21:00</td><td>4.4 ft</td><td>03:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue May 02</td><td>21:50</td><td>4.6 ft</td><td>04:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed May 03</td><td>22:40</td><td>4.6 ft</td><td>04:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu May 04</td><td>23:30</td><td>4.4 ft</td><td>05:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri May 05</td><td>00:20</td><td>4.1 ft</td><td>06:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat May 06</td><td>01:10</td><td>3.7 ft</td><td>07:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun May 07</td><td>02:00</td><td>3.4 ft</td><td>08:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon May 08</td><td>02:50</td><td>3.0 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue May 09</td><td>03:40</td><td>2.9 ft</td><td>09:52</td><td>1.6 ft</td><td>🌕</td></tr>
      <tr><td>Wed May 10</td><td>04:30</td><td>2.8 ft</td><td>10:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu May 11</td><td>05:20</td><td>2.9 ft</td><td>11:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri May 12</td><td>06:10</td><td>3.2 ft</td><td>12:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat May 13</td><td>07:00</td><td>3.5 ft</td><td>13:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun May 14</td><td>07:50</td><td>3.9 ft</td><td>14:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon May 15</td><td>08:40</td><td>4.2 ft</td><td>14:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue May 16</td><td>09:30</td><td>4.5 ft</td><td>15:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed May 17</td><td>10:20</td><td>4.6 ft</td><td>16:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu May 18</td><td>11:10</td><td>4.5 ft</td><td>17:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri May 19</td><td>12:00</td><td>4.3 ft</td><td>18:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat May 20</td><td>12:50</td><td>4.0 ft</td><td>19:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun May 21</td><td>13:40</td><td>3.7 ft</td><td>19:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon May 22</td><td>14:30</td><td>3.3 ft</td><td>20:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue May 23</td><td>15:20</td><td>3.0 ft</td><td>21:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed May 24</td><td>16:10</td><td>2.8 ft</td><td>22:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu May 25</td><td>17:00</td><td>2.8 ft</td><td>23:12</td><td>1.7 ft</td><td>🌑</td></tr>
      <tr><td>Fri May 26</td><td>17:50</td><td>3.0 ft</td><td>00:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat May 27</td><td>18:40</td><td>3.2 ft</td><td>00:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun May 28</td><td>19:30</td><td>3.6 ft</td><td>01:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon May 29</td><td>20:20</td><td>4.0 ft</td><td>02:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue May 30</td><td>21:10</td><td>4.3 ft</td><td>03:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed May 31</td><td>22:00</td><td>4.5 ft</td><td>04:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jun 01</td><td>22:50</td><td>4.6 ft</td><td>05:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jun 02</td><td>23:40</td><td>4.5 ft</td><td>05:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 03</td><td>00:30</td><td>4.3 ft</td><td>06:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jun 04</td><td>01:20</td><td>3.9 ft</td><td>07:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jun 05</td><td>02:10</td><td>3.6 ft</td><td>08:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Jun 06</td><td>03:00</td><td>3.2 ft</td><td>09:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Jun 07</td><td>03:50</td><td>2.9 ft</td><td>10:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jun 08</td><td>04:40</td><td>2.8 ft</td><td>10:52</td><td>1.7 ft</td><td>🌕</td></tr>
      <tr><td>Fri Jun 09</td><td>05:30</td><td>2.8 ft</td><td>11:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 10</td><td>06:20</td><td>3.0 ft</td><td>12:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jun 11</td><td>07:10</td><td>3.3 ft</td><td>13:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Jun 12</td><td>08:00</td><td>3.7 ft</td><td>14:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Jun 13</td><td>08:50</td><td>4.1 ft</td><td>15:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jun 14</td><td>09:40</td><td>4.4 ft</td><td>15:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jun 15</td><td>10:30</td><td>4.6 ft</td><td>16:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jun 16</td><td>11:20</td><td>4.6 ft</td><td>17:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Jun 17</td><td>12:10</td><td>4.5 ft</td><td>18:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jun 18</td><td>13:00</td><td>4.2 ft</td><td>19:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Jun 19</td><td>13:50</td><td>3.9 ft</td><td>20:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Jun 20</td><td>14:40</td><td>3.5 ft</td><td>20:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jun 21</td><td>15:30</td><td>3.1 ft</td><td>21:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Jun 22</td><td>16:20</td><td>2.9 ft</td><td>22:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jun 23</td><td>17:10</td><td>2.8 ft</td><td>23:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jun 24</td><td>18:00</td><td>2.9 ft</td><td>00:12</td><td>1.6 ft</td><td>🌑</td></tr>
      <tr><td>Sun Jun 25</td><td>18:50</td><td>3.1 ft</td><td>01:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Jun 26</td><td>19:40</td><td>3.4 ft</td><td>01:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Jun 27</td><td>20:30</td><td>3.8 ft</td><td>02:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Jun 28</td><td>21:20</td><td>4.1 ft</td><td>03:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Jun 29</td><td>22:10</td><td>4.4 ft</td><td>04:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jun 30</td><td>23:00</td><td>4.6 ft</td><td>05:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 01</td><td>23:50</td><td>4.6 ft</td><td>06:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 02</td><td>00:40</td><td>4.4 ft</td><td>06:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 03</td><td>01:30</td><td>4.1 ft</td><td>07:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Jul 04</td><td>02:20</td><td>3.8 ft</td><td>08:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Jul 05</td><td>03:10</td><td>3.4 ft</td><td>09:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Jul 06</td><td>04:00</td><td>3.1 ft</td><td>10:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jul 07</td><td>04:50</td><td>2.9 ft</td><td>11:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 08</td><td>05:40</td><td>2.8 ft</td><td>11:52</td><td>1.7 ft</td><td>🌕</td></tr>
      <tr><td>Sun Jul 09</td><td>06:30</td><td>2.9 ft</td><td>12:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 10</td><td>07:20</td><td>3.1 ft</td><td>13:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Jul 11</td><td>08:10</td><td>3.5 ft</td><td>14:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jul 12</td><td>09:00</td><td>3.9 ft</td><td>15:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Jul 13</td><td>09:50</td><td>4.2 ft</td><td>16:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Jul 14</td><td>10:40</td><td>4.5 ft</td><td>16:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jul 15</td><td>11:30</td><td>4.6 ft</td><td>17:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 16</td><td>12:20</td><td>4.6 ft</td><td>18:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 17</td><td>13:10</td><td>4.4 ft</td><td>19:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Jul 18</td><td>14:00</td><td>4.1 ft</td><td>20:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jul 19</td><td>14:50</td><td>3.7 ft</td><td>21:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Jul 20</td><td>15:40</td><td>3.3 ft</td><td>21:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Jul 21</td><td>16:30</td><td>3.0 ft</td><td>22:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 22</td><td>17:20</td><td>2.8 ft</td><td>23:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Jul 23</td><td>18:10</td><td>2.8 ft</td><td>00:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Jul 24</td><td>19:00</td><td>2.9 ft</td><td>01:12</td><td>1.6 ft</td><td>🌑</td></tr>
      <tr><td>Tue Jul 25</td><td>19:50</td><td>3.2 ft</td><td>02:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Jul 26</td><td>20:40</td><td>3.6 ft</td><td>02:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Jul 27</td><td>21:30</td><td>4.0 ft</td><td>03:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Jul 28</td><td>22:20</td><td>4.3 ft</td><td>04:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Jul 29</td><td>23:10</td><td>4.5 ft</td><td>05:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jul 30</td><td>00:00</td><td>4.6 ft</td><td>06:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Jul 31</td><td>00:50</td><td>4.5 ft</td><td>07:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 01</td><td>01:40</td><td>4.3 ft</td><td>07:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Aug 02</td><td>02:30</td><td>4.0 ft</td><td>08:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Aug 03</td><td>03:20</td><td>3.6 ft</td><td>09:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Aug 04</td><td>04:10</td><td>3.2 ft</td><td>10:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Aug 05</td><td>05:00</td><td>3.0 ft</td><td>11:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Aug 06</td><td>05:50</td><td>2.8 ft</td><td>12:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Aug 07</td><td>06:40</td><td>2.8 ft</td><td>12:52</td><td>1.7 ft</td><td>🌕</td></tr>
      <tr><td>Tue Aug 08</td><td>07:30</td><td>3.0 ft</td><td>13:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 09</td><td>08:20</td><td>3.3 ft</td><td>14:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Aug 10</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Aug 11</td><td>10:00</td><td>4.0 ft</td><td>16:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Aug 12</td><td>10:50</td><td>4.3 ft</td><td>17:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Aug 13</td><td>11:40</td><td>4.5 ft</td><td>17:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Aug 14</td><td>12:30</td><td>4.6 ft</td><td>18:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 15</td><td>13:20</td><td>4.5 ft</td><td>19:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Aug 16</td><td>14:10</td><td>4.2 ft</td><td>20:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Aug 17</td><td>15:00</td><td>3.9 ft</td><td>21:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Aug 18</td><td>15:50</td><td>3.5 ft</td><td>22:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Aug 19</td><td>16:40</td><td>3.2 ft</td><td>22:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Aug 20</td><td>17:30</td><td>2.9 ft</td><td>23:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Aug 21</td><td>18:20</td><td>2.8 ft</td><td>00:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Aug 22</td><td>19:10</td><td>2.9 ft</td><td>01:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 23</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td>🌑</td></tr>
      <tr><td>Thu Aug 24</td><td>20:50</td><td>3.4 ft</td><td>03:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Aug 25</td><td>21:40</td><td>3.7 ft</td><td>03:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Aug 26</td><td>22:30</td><td>4.1 ft</td><td>04:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Aug 27</td><td>23:20</td><td>4.4 ft</td><td>05:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Aug 28</td><td>00:10</td><td>4.6 ft</td><td>06:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 29</td><td>01:00</td><td>4.6 ft</td><td>07:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Aug 30</td><td>01:50</td><td>4.4 ft</td><td>08:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Aug 31</td><td>02:40</td><td>4.2 ft</td><td>08:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Sep 01</td><td>03:30</td><td>3.8 ft</td><td>09:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Sep 02</td><td>04:20</td><td>3.4 ft</td><td>10:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Sep 03</td><td>05:10</td><td>3.1 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Sep 04</td><td>06:00</td><td>2.9 ft</td><td>12:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Sep 05</td><td>06:50</td><td>2.8 ft</td><td>13:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Sep 06</td><td>07:40</td><td>2.9 ft</td><td>13:52</td><td>1.6 ft</td><td>🌕</td></tr>
      <tr><td>Thu Sep 07</td><td>08:30</td><td>3.1 ft</td><td>14:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Sep 08</td><td>09:20</td><td>3.5 ft</td><td>15:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Sep 09</td><td>10:10</td><td>3.8 ft</td><td>16:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Sep 10</td><td>11:00</td><td>4.2 ft</td><td>17:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Sep 11</td><td>11:50</td><td>4.5 ft</td><td>18:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Sep 12</td><td>12:40</td><td>4.6 ft</td><td>18:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Sep 13</td><td>13:30</td><td>4.6 ft</td><td>19:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Sep 14</td><td>14:20</td><td>4.4 ft</td><td>20:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Sep 15</td><td>15:10</td><td>4.1 ft</td><td>21:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Sep 16</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Sep 17</td><td>16:50</td><td>3.3 ft</td><td>23:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Sep 18</td><td>17:40</td><td>3.0 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Sep 19</td><td>18:30</td><td>2.8 ft</td><td>00:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Sep 20</td><td>19:20</td><td>2.8 ft</td><td>01:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Sep 21</td><td>20:10</td><td>2.9 ft</td><td>02:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 22</td><td>21:00</td><td>3.2 ft</td><td>03:12</td><td>1.4 ft</td><td>🌑</td></tr>
      <tr><td>Sat Sep 23</td><td>21:50</td><td>3.5 ft</td><td>04:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Sep 24</td><td>22:40</td><td>3.9 ft</td><td>04:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Sep 25</td><td>23:30</td><td>4.3 ft</td><td>05:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Sep 26</td><td>00:20</td><td>4.5 ft</td><td>06:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Sep 27</td><td>01:10</td><td>4.6 ft</td><td>07:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Sep 28</td><td>02:00</td><td>4.5 ft</td><td>08:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Sep 29</td><td>02:50</td><td>4.3 ft</td><td>09:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Sep 30</td><td>03:40</td><td>4.0 ft</td><td>09:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Oct 01</td><td>04:30</td><td>3.6 ft</td><td>10:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Oct 02</td><td>05:20</td><td>3.3 ft</td><td>11:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Oct 03</td><td>06:10</td><td>3.0 ft</td><td>12:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Oct 04</td><td>07:00</td><td>2.8 ft</td><td>13:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Oct 05</td><td>07:50</td><td>2.8 ft</td><td>14:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Oct 06</td><td>08:40</td><td>3.0 ft</td><td>14:52</td><td>1.6 ft</td><td>🌕</td></tr>
      <tr><td>Sat Oct 07</td><td>09:30</td><td>3.3 ft</td><td>15:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Oct 08</td><td>10:20</td><td>3.6 ft</td><td>16:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Oct 09</td><td>11:10</td><td>4.0 ft</td><td>17:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Tue Oct 10</td><td>12:00</td><td>4.3 ft</td><td>18:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Oct 11</td><td>12:50</td><td>4.5 ft</td><td>19:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Oct 12</td><td>13:40</td><td>4.6 ft</td><td>19:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 13</td><td>14:30</td><td>4.5 ft</td><td>20:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 14</td><td>15:20</td><td>4.3 ft</td><td>21:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Oct 15</td><td>16:10</td><td>3.9 ft</td><td>22:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Oct 16</td><td>17:00</td><td>3.5 ft</td><td>23:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Tue Oct 17</td><td>17:50</td><td>3.2 ft</td><td>00:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Oct 18</td><td>18:40</td><td>2.9 ft</td><td>00:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Oct 19</td><td>19:30</td><td>2.8 ft</td><td>01:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Oct 20</td><td>20:20</td><td>2.8 ft</td><td>02:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Oct 21</td><td>21:10</td><td>3.0 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Oct 22</td><td>22:00</td><td>3.3 ft</td><td>04:12</td><td>1.4 ft</td><td>🌑</td></tr>
      <tr><td>Mon Oct 23</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Oct 24</td><td>23:40</td><td>4.1 ft</td><td>05:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Oct 25</td><td>00:30</td><td>4.4 ft</td><td>06:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Oct 26</td><td>01:20</td><td>4.6 ft</td><td>07:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 27</td><td>02:10</td><td>4.6 ft</td><td>08:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Oct 28</td><td>03:00</td><td>4.5 ft</td><td>09:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Oct 29</td><td>03:50</td><td>4.2 ft</td><td>10:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Oct 30</td><td>04:40</td><td>3.8 ft</td><td>10:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Oct 31</td><td>05:30</td><td>3.5 ft</td><td>11:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Nov 01</td><td>06:20</td><td>3.1 ft</td><td>12:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Nov 02</td><td>07:10</td><td>2.9 ft</td><td>13:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Nov 03</td><td>08:00</td><td>2.8 ft</td><td>14:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Nov 04</td><td>08:50</td><td>2.9 ft</td><td>15:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 05</td><td>09:40</td><td>3.1 ft</td><td>15:52</td><td>1.5 ft</td><td>🌕</td></tr>
      <tr><td>Mon Nov 06</td><td>10:30</td><td>3.4 ft</td><td>16:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Nov 07</td><td>11:20</td><td>3.8 ft</td><td>17:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Nov 08</td><td>12:10</td><td>4.2 ft</td><td>18:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Nov 09</td><td>13:00</td><td>4.4 ft</td><td>19:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Nov 10</td><td>13:50</td><td>4.6 ft</td><td>20:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Nov 11</td><td>14:40</td><td>4.6 ft</td><td>20:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 12</td><td>15:30</td><td>4.4 ft</td><td>21:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Nov 13</td><td>16:20</td><td>4.1 ft</td><td>22:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Nov 14</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Nov 15</td><td>18:00</td><td>3.4 ft</td><td>00:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Nov 16</td><td>18:50</td><td>3.1 ft</td><td>01:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Nov 17</td><td>19:40</td><td>2.9 ft</td><td>01:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Nov 18</td><td>20:30</td><td>2.8 ft</td><td>02:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Nov 19</td><td>21:20</td><td>2.9 ft</td><td>03:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 20</td><td>22:10</td><td>3.2 ft</td><td>04:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Tue Nov 21</td><td>23:00</td><td>3.5 ft</td><td>05:12</td><td>1.3 ft</td><td>🌑</td></tr>
      <tr><td>Wed Nov 22</td><td>23:50</td><td>3.9 ft</td><td>06:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Nov 23</td><td>00:40</td><td>4.2 ft</td><td>06:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Nov 24</td><td>01:30</td><td>4.5 ft</td><td>07:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Nov 25</td><td>02:20</td><td>4.6 ft</td><td>08:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Nov 26</td><td>03:10</td><td>4.5 ft</td><td>09:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Nov 27</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Nov 28</td><td>04:50</td><td>4.0 ft</td><td>11:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Nov 29</td><td>05:40</td><td>3.7 ft</td><td>11:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Nov 30</td><td>06:30</td><td>3.3 ft</td><td>12:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Dec 01</td><td>07:20</td><td>3.0 ft</td><td>13:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Dec 02</td><td>08:10</td><td>2.8 ft</td><td>14:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Dec 03</td><td>09:00</td><td>2.8 ft</td><td>15:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Dec 04</td><td>09:50</td><td>3.0 ft</td><td>16:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 05</td><td>10:40</td><td>3.2 ft</td><td>16:52</td><td>1.4 ft</td><td>🌕</td></tr>
      <tr><td>Wed Dec 06</td><td>11:30</td><td>3.6 ft</td><td>17:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Dec 07</td><td>12:20</td><td>4.0 ft</td><td>18:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Dec 08</td><td>13:10</td><td>4.3 ft</td><td>19:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Dec 09</td><td>14:00</td><td>4.5 ft</td><td>20:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 10</td><td>14:50</td><td>4.6 ft</td><td>21:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Dec 11</td><td>15:40</td><td>4.5 ft</td><td>21:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Dec 12</td><td>16:30</td><td>4.3 ft</td><td>22:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Dec 13</td><td>17:20</td><td>3.9 ft</td><td>23:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Dec 14</td><td>18:10</td><td>3.6 ft</td><td>00:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Dec 15</td><td>19:00</td><td>3.2 ft</td><td>01:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Dec 16</td><td>19:50</td><td>2.9 ft</td><td>02:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 17</td><td>20:40</td><td>2.8 ft</td><td>02:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Dec 18</td><td>21:30</td><td>2.8 ft</td><td>03:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Dec 19</td><td>22:20</td><td>3.0 ft</td><td>04:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Dec 20</td><td>23:10</td><td>3.3 ft</td><td>05:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Dec 21</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td>🌑</td></tr>
      <tr><td>Fri Dec 22</td><td>00:50</td><td>4.1 ft</td><td>07:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Dec 23</td><td>01:40</td><td>4.4 ft</td><td>07:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Dec 24</td><td>02:30</td><td>4.6 ft</td><td>08:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Dec 25</td><td>03:20</td><td>4.6 ft</td><td>09:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Dec 26</td><td>04:10</td><td>4.5 ft</td><td>10:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Dec 27</td><td>05:00</td><td>4.2 ft</td><td>11:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Dec 28</td><td>05:50</td><td>3.9 ft</td><td>12:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Dec 29</td><td>06:40</td><td>3.5 ft</td><td>12:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Dec 30</td><td>07:30</td><td>3.1 ft</td><td>13:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Dec 31</td><td>08:20</td><td>2.9 ft</td><td>14:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Jan 01</td><td>09:10</td><td>2.8 ft</td><td>15:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Jan 02</td><td>10:00</td><td>2.9 ft</td><td>16:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jan 03</td><td>10:50</td><td>3.1 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Jan 04</td><td>11:40</td><td>3.4 ft</td><td>17:52</td><td>1.3 ft</td><td>🌕</td></tr>
      <tr><td>Fri Jan 05</td><td>12:30</td><td>3.8 ft</td><td>18:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Jan 06</td><td>13:20</td><td>4.1 ft</td><td>19:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Jan 07</td><td>14:10</td><td>4.4 ft</td><td>20:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Jan 08</td><td>15:00</td><td>4.6 ft</td><td>21:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue Jan 09</td><td>15:50</td><td>4.6 ft</td><td>22:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jan 10</td><td>16:40</td><td>4.4 ft</td><td>22:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jan 11</td><td>17:30</td><td>4.1 ft</td><td>23:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Jan 12</td><td>18:20</td><td>3.8 ft</td><td>00:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Jan 13</td><td>19:10</td><td>3.4 ft</td><td>01:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun Jan 14</td><td>20:00</td><td>3.1 ft</td><td>02:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Jan 15</td><td>20:50</td><td>2.9 ft</td><td>03:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jan 16</td><td>21:40</td><td>2.8 ft</td><td>03:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jan 17</td><td>22:30</td><td>2.9 ft</td><td>04:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jan 18</td><td>23:20</td><td>3.1 ft</td><td>05:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jan 19</td><td>00:10</td><td>3.5 ft</td><td>06:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Jan 20</td><td>01:00</td><td>3.9 ft</td><td>07:12</td><td>1.0 ft</td><td>🌑</td></tr>
      <tr><td>Sun Jan 21</td><td>01:50</td><td>4.2 ft</td><td>08:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Jan 22</td><td>02:40</td><td>4.5 ft</td><td>08:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Jan 23</td><td>03:30</td><td>4.6 ft</td><td>09:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jan 24</td><td>04:20</td><td>4.6 ft</td><td>10:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jan 25</td><td>05:10</td><td>4.4 ft</td><td>11:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jan 26</td><td>06:00</td><td>4.1 ft</td><td>12:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Jan 27</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sun Jan 28</td><td>07:40</td><td>3.3 ft</td><td>13:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Jan 29</td><td>08:30</td><td>3.0 ft</td><td>14:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jan 30</td><td>09:20</td><td>2.8 ft</td><td>15:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jan 31</td><td>10:10</td><td>2.8 ft</td><td>16:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Feb 01</td><td>11:00</td><td>2.9 ft</td><td>17:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 02</td><td>11:50</td><td>3.2 ft</td><td>18:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Feb 03</td><td>12:40</td><td>3.6 ft</td><td>18:52</td><td>1.2 ft</td><td>🌕</td></tr>
      <tr><td>Sun Feb 04</td><td>13:30</td><td>3.9 ft</td><td>19:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Feb 05</td><td>14:20</td><td>4.3 ft</td><td>20:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Feb 06</td><td>15:10</td><td>4.5 ft</td><td>21:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Feb 07</td><td>16:00</td><td>4.6 ft</td><td>22:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Feb 08</td><td>16:50</td><td>4.5 ft</td><td>23:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 09</td><td>17:40</td><td>4.3 ft</td><td>23:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Feb 10</td><td>18:30</td><td>4.0 ft</td><td>00:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Feb 11</td><td>19:20</td><td>3.6 ft</td><td>01:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Feb 12</td><td>20:10</td><td>3.2 ft</td><td>02:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Feb 13</td><td>21:00</td><td>3.0 ft</td><td>03:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Feb 14</td><td>21:50</td><td>2.8 ft</td><td>04:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Feb 15</td><td>22:40</td><td>2.8 ft</td><td>04:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Feb 16</td><td>23:30</td><td>3.0 ft</td><td>05:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Feb 17</td><td>00:20</td><td>3.3 ft</td><td>06:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Feb 18</td><td>01:10</td><td>3.7 ft</td><td>07:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Feb 19</td><td>02:00</td><td>4.0 ft</td><td>08:12</td><td>0.9 ft</td><td>🌑</td></tr>
      <tr><td>Tue Feb 20</td><td>02:50</td><td>4.3 ft</td><td>09:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Feb 21</td><td>03:40</td><td>4.5 ft</td><td>09:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Feb 22</td><td>04:30</td><td>4.6 ft</td><td>10:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Feb 23</td><td>05:20</td><td>4.5 ft</td><td>11:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Feb 24</td><td>06:10</td><td>4.2 ft</td><td>12:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Feb 25</td><td>07:00</td><td>3.9 ft</td><td>13:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Feb 26</td><td>07:50</td><td>3.5 ft</td><td>14:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Feb 27</td><td>08:40</td><td>3.2 ft</td><td>14:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Feb 28</td><td>09:30</td><td>2.9 ft</td><td>15:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Mar 01</td><td>10:20</td><td>2.8 ft</td><td>16:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Mar 02</td><td>11:10</td><td>2.9 ft</td><td>17:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Mar 03</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Mar 04</td><td>12:50</td><td>3.4 ft</td><td>19:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Mar 05</td><td>13:40</td><td>3.7 ft</td><td>19:52</td><td>1.1 ft</td><td>🌕</td></tr>
      <tr><td>Tue Mar 06</td><td>14:30</td><td>4.1 ft</td><td>20:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Mar 07</td><td>15:20</td><td>4.4 ft</td><td>21:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Mar 08</td><td>16:10</td><td>4.6 ft</td><td>22:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Mar 09</td><td>17:00</td><td>4.6 ft</td><td>23:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Mar 10</td><td>17:50</td><td>4.4 ft</td><td>00:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Mar 11</td><td>18:40</td><td>4.2 ft</td><td>00:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Mar 12</td><td>19:30</td><td>3.8 ft</td><td>01:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Mar 13</td><td>20:20</td><td>3.4 ft</td><td>02:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Mar 14</td><td>21:10</td><td>3.1 ft</td><td>03:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Mar 15</td><td>22:00</td><td>2.9 ft</td><td>04:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Mar 16</td><td>22:50</td><td>2.8 ft</td><td>05:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Mar 17</td><td>23:40</td><td>2.9 ft</td><td>05:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Mar 18</td><td>00:30</td><td>3.1 ft</td><td>06:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Mar 19</td><td>01:20</td><td>3.5 ft</td><td>07:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Mar 20</td><td>02:10</td><td>3.8 ft</td><td>08:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Mar 21</td><td>03:00</td><td>4.2 ft</td><td>09:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Thu Mar 22</td><td>03:50</td><td>4.5 ft</td><td>10:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Mar 23</td><td>04:40</td><td>4.6 ft</td><td>10:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Mar 24</td><td>05:30</td><td>4.6 ft</td><td>11:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Mar 25</td><td>06:20</td><td>4.4 ft</td><td>12:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Mar 26</td><td>07:10</td><td>4.1 ft</td><td>13:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Mar 27</td><td>08:00</td><td>3.7 ft</td><td>14:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Mar 28</td><td>08:50</td><td>3.3 ft</td><td>15:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Mar 29</td><td>09:40</td><td>3.0 ft</td><td>15:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Mar 30</td><td>10:30</td><td>2.8 ft</td><td>16:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Mar 31</td><td>11:20</td><td>2.8 ft</td><td>17:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Apr 01</td><td>12:10</td><td>2.9 ft</td><td>18:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Apr 02</td><td>13:00</td><td>3.2 ft</td><td>19:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Apr 03</td><td>13:50</td><td>3.5 ft</td><td>20:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Apr 04</td><td>14:40</td><td>3.9 ft</td><td>20:52</td><td>1.0 ft</td><td>🌕</td></tr>
      <tr><td>Thu Apr 05</td><td>15:30</td><td>4.3 ft</td><td>21:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Apr 06</td><td>16:20</td><td>4.5 ft</td><td>22:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Apr 07</td><td>17:10</td><td>4.6 ft</td><td>23:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Apr 08</td><td>18:00</td><td>4.5 ft</td><td>00:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Apr 09</td><td>18:50</td><td>4.3 ft</td><td>01:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Apr 10</td><td>19:40</td><td>4.0 ft</td><td>01:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Apr 11</td><td>20:30</td><td>3.6 ft</td><td>02:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Apr 12</td><td>21:20</td><td>3.3 ft</td><td>03:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Apr 13</td><td>22:10</td><td>3.0 ft</td><td>04:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Apr 14</td><td>23:00</td><td>2.8 ft</td><td>05:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Apr 15</td><td>23:50</td><td>2.8 ft</td><td>06:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Apr 16</td><td>00:40</td><td>3.0 ft</td><td>06:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Apr 17</td><td>01:30</td><td>3.3 ft</td><td>07:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Apr 18</td><td>02:20</td><td>3.6 ft</td><td>08:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Apr 19</td><td>03:10</td><td>4.0 ft</td><td>09:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Fri Apr 20</td><td>04:00</td><td>4.3 ft</td><td>10:12</td><td>0.8 ft</td><td>🌑</td></tr>
      <tr><td>Sat Apr 21</td><td>04:50</td><td>4.5 ft</td><td>11:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Apr 22</td><td>05:40</td><td>4.6 ft</td><td>11:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Apr 23</td><td>06:30</td><td>4.5 ft</td><td>12:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Apr 24</td><td>07:20</td><td>4.3 ft</td><td>13:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Apr 25</td><td>08:10</td><td>3.9 ft</td><td>14:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Apr 26</td><td>09:00</td><td>3.5 ft</td><td>15:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Fri Apr 27</td><td>09:50</td><td>3.2 ft</td><td>16:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Apr 28</td><td>10:40</td><td>2.9 ft</td><td>16:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Apr 29</td><td>11:30</td><td>2.8 ft</td><td>17:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Apr 30</td><td>12:20</td><td>2.8 ft</td><td>18:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue May 01</td><td>13:10</td><td>3.0 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed May 02</td><td>14:00</td><td>3.3 ft</td><td>20:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu May 03</td><td>14:50</td><td>3.7 ft</td><td>21:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri May 04</td><td>15:40</td><td>4.1 ft</td><td>21:52</td><td>0.9 ft</td><td>🌕</td></tr>
      <tr><td>Sat May 05</td><td>16:30</td><td>4.4 ft</td><td>22:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun May 06</td><td>17:20</td><td>4.6 ft</td><td>23:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon May 07</td><td>18:10</td><td>4.6 ft</td><td>00:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue May 08</td><td>19:00</td><td>4.5 ft</td><td>01:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed May 09</td><td>19:50</td><td>4.2 ft</td><td>02:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu May 10</td><td>20:40</td><td>3.8 ft</td><td>02:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri May 11</td><td>21:30</td><td>3.5 ft</td><td>03:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat May 12</td><td>22:20</td><td>3.1 ft</td><td>04:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun May 13</td><td>23:10</td><td>2.9 ft</td><td>05:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon May 14</td><td>00:00</td><td>2.8 ft</td><td>06:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue May 15</td><td>00:50</td><td>2.9 ft</td><td>07:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed May 16</td><td>01:40</td><td>3.1 ft</td><td>07:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu May 17</td><td>02:30</td><td>3.4 ft</td><td>08:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri May 18</td><td>03:20</td><td>3.8 ft</td><td>09:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat May 19</td><td>04:10</td><td>4.2 ft</td><td>10:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun May 20</td><td>05:00</td><td>4.4 ft</td><td>11:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Mon May 21</td><td>05:50</td><td>4.6 ft</td><td>12:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Tue May 22</td><td>06:40</td><td>4.6 ft</td><td>12:52</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed May 23</td><td>07:30</td><td>4.4 ft</td><td>13:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu May 24</td><td>08:20</td><td>4.1 ft</td><td>14:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri May 25</td><td>09:10</td><td>3.7 ft</td><td>15:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat May 26</td><td>10:00</td><td>3.4 ft</td><td>16:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sun May 27</td><td>10:50</td><td>3.1 ft</td><td>17:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon May 28</td><td>11:40</td><td>2.9 ft</td><td>17:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue May 29</td><td>12:30</td><td>2.8 ft</td><td>18:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed May 30</td><td>13:20</td><td>2.9 ft</td><td>19:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu May 31</td><td>14:10</td><td>3.2 ft</td><td>20:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Jun 01</td><td>15:00</td><td>3.5 ft</td><td>21:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Jun 02</td><td>15:50</td><td>3.9 ft</td><td>22:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Jun 03</td><td>16:40</td><td>4.2 ft</td><td>22:52</td><td>0.8 ft</td><td>🌕</td></tr>
      <tr><td>Mon Jun 04</td><td>17:30</td><td>4.5 ft</td><td>23:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Jun 05</td><td>18:20</td><td>4.6 ft</td><td>00:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Jun 06</td><td>19:10</td><td>4.5 ft</td><td>01:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jun 07</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Jun 08</td><td>20:50</td><td>4.0 ft</td><td>03:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Jun 09</td><td>21:40</td><td>3.7 ft</td><td>03:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Jun 10</td><td>22:30</td><td>3.3 ft</td><td>04:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Jun 11</td><td>23:20</td><td>3.0 ft</td><td>05:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Jun 12</td><td>00:10</td><td>2.8 ft</td><td>06:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Jun 13</td><td>01:00</td><td>2.8 ft</td><td>07:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Jun 14</td><td>01:50</td><td>3.0 ft</td><td>08:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jun 15</td><td>02:40</td><td>3.2 ft</td><td>08:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Jun 16</td><td>03:30</td><td>3.6 ft</td><td>09:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Jun 17</td><td>04:20</td><td>4.0 ft</td><td>10:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jun 18</td><td>05:10</td><td>4.3 ft</td><td>11:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jun 19</td><td>06:00</td><td>4.5 ft</td><td>12:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Wed Jun 20</td><td>06:50</td><td>4.6 ft</td><td>13:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jun 21</td><td>07:40</td><td>4.5 ft</td><td>13:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Jun 22</td><td>08:30</td><td>4.3 ft</td><td>14:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Jun 23</td><td>09:20</td><td>4.0 ft</td><td>15:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Jun 24</td><td>10:10</td><td>3.6 ft</td><td>16:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Jun 25</td><td>11:00</td><td>3.2 ft</td><td>17:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Jun 26</td><td>11:50</td><td>2.9 ft</td><td>18:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Jun 27</td><td>12:40</td><td>2.8 ft</td><td>18:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Jun 28</td><td>13:30</td><td>2.8 ft</td><td>19:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Jun 29</td><td>14:20</td><td>3.0 ft</td><td>20:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jun 30</td><td>15:10</td><td>3.3 ft</td><td>21:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Jul 01</td><td>16:00</td><td>3.7 ft</td><td>22:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Jul 02</td><td>16:50</td><td>4.1 ft</td><td>23:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Jul 03</td><td>17:40</td><td>4.4 ft</td><td>23:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Wed Jul 04</td><td>18:30</td><td>4.6 ft</td><td>00:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Jul 05</td><td>19:20</td><td>4.6 ft</td><td>01:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Jul 06</td><td>20:10</td><td>4.5 ft</td><td>02:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Jul 07</td><td>21:00</td><td>4.2 ft</td><td>03:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Jul 08</td><td>21:50</td><td>3.9 ft</td><td>04:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Jul 09</td><td>22:40</td><td>3.5 ft</td><td>04:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Jul 10</td><td>23:30</td><td>3.1 ft</td><td>05:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Jul 11</td><td>00:20</td><td>2.9 ft</td><td>06:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Jul 12</td><td>01:10</td><td>2.8 ft</td><td>07:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Jul 13</td><td>02:00</td><td>2.9 ft</td><td>08:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 14</td><td>02:50</td><td>3.1 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Jul 15</td><td>03:40</td><td>3.4 ft</td><td>09:52</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Jul 16</td><td>04:30</td><td>3.8 ft</td><td>10:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Jul 17</td><td>05:20</td><td>4.1 ft</td><td>11:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Jul 18</td><td>06:10</td><td>4.4 ft</td><td>12:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Jul 19</td><td>07:00</td><td>4.6 ft</td><td>13:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Fri Jul 20</td><td>07:50</td><td>4.6 ft</td><td>14:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Jul 21</td><td>08:40</td><td>4.4 ft</td><td>14:52</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Jul 22</td><td>09:30</td><td>4.1 ft</td><td>15:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Jul 23</td><td>10:20</td><td>3.8 ft</td><td>16:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Jul 24</td><td>11:10</td><td>3.4 ft</td><td>17:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Jul 25</td><td>12:00</td><td>3.1 ft</td><td>18:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Jul 26</td><td>12:50</td><td>2.9 ft</td><td>19:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Jul 27</td><td>13:40</td><td>2.8 ft</td><td>19:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Jul 28</td><td>14:30</td><td>2.9 ft</td><td>20:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Jul 29</td><td>15:20</td><td>3.1 ft</td><td>21:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Jul 30</td><td>16:10</td><td>3.5 ft</td><td>22:22</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Jul 31</td><td>17:00</td><td>3.9 ft</td><td>23:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Aug 01</td><td>17:50</td><td>4.2 ft</td><td>00:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Aug 02</td><td>18:40</td><td>4.5 ft</td><td>00:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Fri Aug 03</td><td>19:30</td><td>4.6 ft</td><td>01:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Aug 04</td><td>20:20</td><td>4.6 ft</td><td>02:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Aug 05</td><td>21:10</td><td>4.4 ft</td><td>03:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Aug 06</td><td>22:00</td><td>4.1 ft</td><td>04:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Aug 07</td><td>22:50</td><td>3.7 ft</td><td>05:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Wed Aug 08</td><td>23:40</td><td>3.3 ft</td><td>05:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Aug 09</td><td>00:30</td><td>3.0 ft</td><td>06:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Aug 10</td><td>01:20</td><td>2.8 ft</td><td>07:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Aug 11</td><td>02:10</td><td>2.8 ft</td><td>08:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Aug 12</td><td>03:00</td><td>2.9 ft</td><td>09:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Aug 13</td><td>03:50</td><td>3.2 ft</td><td>10:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Aug 14</td><td>04:40</td><td>3.6 ft</td><td>10:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Aug 15</td><td>05:30</td><td>3.9 ft</td><td>11:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Aug 16</td><td>06:20</td><td>4.3 ft</td><td>12:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Aug 17</td><td>07:10</td><td>4.5 ft</td><td>13:22</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sat Aug 18</td><td>08:00</td><td>4.6 ft</td><td>14:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Sun Aug 19</td><td>08:50</td><td>4.5 ft</td><td>15:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Aug 20</td><td>09:40</td><td>4.3 ft</td><td>15:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Aug 21</td><td>10:30</td><td>4.0 ft</td><td>16:42</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Aug 22</td><td>11:20</td><td>3.6 ft</td><td>17:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Aug 23</td><td>12:10</td><td>3.2 ft</td><td>18:22</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Aug 24</td><td>13:00</td><td>3.0 ft</td><td>19:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Aug 25</td><td>13:50</td><td>2.8 ft</td><td>20:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Aug 26</td><td>14:40</td><td>2.8 ft</td><td>20:52</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Aug 27</td><td>15:30</td><td>3.0 ft</td><td>21:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Aug 28</td><td>16:20</td><td>3.3 ft</td><td>22:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Wed Aug 29</td><td>17:10</td><td>3.7 ft</td><td>23:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Aug 30</td><td>18:00</td><td>4.0 ft</td><td>00:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Aug 31</td><td>18:50</td><td>4.3 ft</td><td>01:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Sep 01</td><td>19:40</td><td>4.5 ft</td><td>01:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Sun Sep 02</td><td>20:30</td><td>4.6 ft</td><td>02:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Sep 03</td><td>21:20</td><td>4.5 ft</td><td>03:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Sep 04</td><td>22:10</td><td>4.2 ft</td><td>04:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Wed Sep 05</td><td>23:00</td><td>3.9 ft</td><td>05:12</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Sep 06</td><td>23:50</td><td>3.5 ft</td><td>06:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Sep 07</td><td>00:40</td><td>3.2 ft</td><td>06:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Sep 08</td><td>01:30</td><td>2.9 ft</td><td>07:42</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Sep 09</td><td>02:20</td><td>2.8 ft</td><td>08:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Mon Sep 10</td><td>03:10</td><td>2.9 ft</td><td>09:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Sep 11</td><td>04:00</td><td>3.0 ft</td><td>10:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Sep 12</td><td>04:50</td><td>3.4 ft</td><td>11:02</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Thu Sep 13</td><td>05:40</td><td>3.7 ft</td><td>11:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Sep 14</td><td>06:30</td><td>4.1 ft</td><td>12:42</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sat Sep 15</td><td>07:20</td><td>4.4 ft</td><td>13:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Sep 16</td><td>08:10</td><td>4.6 ft</td><td>14:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Mon Sep 17</td><td>09:00</td><td>4.6 ft</td><td>15:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Tue Sep 18</td><td>09:50</td><td>4.4 ft</td><td>16:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Sep 19</td><td>10:40</td><td>4.2 ft</td><td>16:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Thu Sep 20</td><td>11:30</td><td>3.8 ft</td><td>17:42</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Fri Sep 21</td><td>12:20</td><td>3.4 ft</td><td>18:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Sat Sep 22</td><td>13:10</td><td>3.1 ft</td><td>19:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Sep 23</td><td>14:00</td><td>2.9 ft</td><td>20:12</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Sep 24</td><td>14:50</td><td>2.8 ft</td><td>21:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Sep 25</td><td>15:40</td><td>2.9 ft</td><td>21:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Sep 26</td><td>16:30</td><td>3.1 ft</td><td>22:42</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Sep 27</td><td>17:20</td><td>3.4 ft</td><td>23:32</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Fri Sep 28</td><td>18:10</td><td>3.8 ft</td><td>00:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Sep 29</td><td>19:00</td><td>4.2 ft</td><td>01:12</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Sun Sep 30</td><td>19:50</td><td>4.5 ft</td><td>02:02</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Mon Oct 01</td><td>20:40</td><td>4.6 ft</td><td>02:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Tue Oct 02</td><td>21:30</td><td>4.6 ft</td><td>03:42</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Oct 03</td><td>22:20</td><td>4.4 ft</td><td>04:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Oct 04</td><td>23:10</td><td>4.1 ft</td><td>05:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Fri Oct 05</td><td>00:00</td><td>3.7 ft</td><td>06:12</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Sat Oct 06</td><td>00:50</td><td>3.3 ft</td><td>07:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Oct 07</td><td>01:40</td><td>3.0 ft</td><td>07:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Oct 08</td><td>02:30</td><td>2.8 ft</td><td>08:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Tue Oct 09</td><td>03:20</td><td>2.8 ft</td><td>09:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Oct 10</td><td>04:10</td><td>2.9 ft</td><td>10:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Oct 11</td><td>05:00</td><td>3.2 ft</td><td>11:12</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Fri Oct 12</td><td>05:50</td><td>3.5 ft</td><td>12:02</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sat Oct 13</td><td>06:40</td><td>3.9 ft</td><td>12:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Oct 14</td><td>07:30</td><td>4.3 ft</td><td>13:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Mon Oct 15</td><td>08:20</td><td>4.5 ft</td><td>14:32</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Tue Oct 16</td><td>09:10</td><td>4.6 ft</td><td>15:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Oct 17</td><td>10:00</td><td>4.5 ft</td><td>16:12</td><td>0.6 ft</td><td>🌑</td></tr>
      <tr><td>Thu Oct 18</td><td>10:50</td><td>4.3 ft</td><td>17:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Oct 19</td><td>11:40</td><td>4.0 ft</td><td>17:52</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sat Oct 20</td><td>12:30</td><td>3.6 ft</td><td>18:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Oct 21</td><td>13:20</td><td>3.3 ft</td><td>19:32</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Mon Oct 22</td><td>14:10</td><td>3.0 ft</td><td>20:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Tue Oct 23</td><td>15:00</td><td>2.8 ft</td><td>21:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Wed Oct 24</td><td>15:50</td><td>2.8 ft</td><td>22:02</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Oct 25</td><td>16:40</td><td>3.0 ft</td><td>22:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Oct 26</td><td>17:30</td><td>3.3 ft</td><td>23:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sat Oct 27</td><td>18:20</td><td>3.6 ft</td><td>00:32</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Sun Oct 28</td><td>19:10</td><td>4.0 ft</td><td>01:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Mon Oct 29</td><td>20:00</td><td>4.3 ft</td><td>02:12</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Oct 30</td><td>20:50</td><td>4.5 ft</td><td>03:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Wed Oct 31</td><td>21:40</td><td>4.6 ft</td><td>03:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Thu Nov 01</td><td>22:30</td><td>4.5 ft</td><td>04:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Nov 02</td><td>23:20</td><td>4.3 ft</td><td>05:32</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sat Nov 03</td><td>00:10</td><td>3.9 ft</td><td>06:22</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Sun Nov 04</td><td>01:00</td><td>3.5 ft</td><td>07:12</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Mon Nov 05</td><td>01:50</td><td>3.2 ft</td><td>08:02</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Nov 06</td><td>02:40</td><td>2.9 ft</td><td>08:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Wed Nov 07</td><td>03:30</td><td>2.8 ft</td><td>09:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Thu Nov 08</td><td>04:20</td><td>2.8 ft</td><td>10:32</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Nov 09</td><td>05:10</td><td>3.0 ft</td><td>11:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sat Nov 10</td><td>06:00</td><td>3.3 ft</td><td>12:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Sun Nov 11</td><td>06:50</td><td>3.7 ft</td><td>13:02</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Nov 12</td><td>07:40</td><td>4.1 ft</td><td>13:52</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Nov 13</td><td>08:30</td><td>4.4 ft</td><td>14:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Wed Nov 14</td><td>09:20</td><td>4.6 ft</td><td>15:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Thu Nov 15</td><td>10:10</td><td>4.6 ft</td><td>16:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Nov 16</td><td>11:00</td><td>4.5 ft</td><td>17:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Sat Nov 17</td><td>11:50</td><td>4.2 ft</td><td>18:02</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Sun Nov 18</td><td>12:40</td><td>3.8 ft</td><td>18:52</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Mon Nov 19</td><td>13:30</td><td>3.5 ft</td><td>19:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Nov 20</td><td>14:20</td><td>3.1 ft</td><td>20:32</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Wed Nov 21</td><td>15:10</td><td>2.9 ft</td><td>21:22</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Thu Nov 22</td><td>16:00</td><td>2.8 ft</td><td>22:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Fri Nov 23</td><td>16:50</td><td>2.9 ft</td><td>23:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sat Nov 24</td><td>17:40</td><td>3.1 ft</td><td>23:52</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Sun Nov 25</td><td>18:30</td><td>3.4 ft</td><td>00:42</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Mon Nov 26</td><td>19:20</td><td>3.8 ft</td><td>01:32</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Nov 27</td><td>20:10</td><td>4.2 ft</td><td>02:22</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Wed Nov 28</td><td>21:00</td><td>4.4 ft</td><td>03:12</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Thu Nov 29</td><td>21:50</td><td>4.6 ft</td><td>04:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Fri Nov 30</td><td>22:40</td><td>4.6 ft</td><td>04:52</td><td>0.6 ft</td><td>🌕</td></tr>
      <tr><td>Sat Dec 01</td><td>23:30</td><td>4.4 ft</td><td>05:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Sun Dec 02</td><td>00:20</td><td>4.1 ft</td><td>06:32</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Mon Dec 03</td><td>01:10</td><td>3.8 ft</td><td>07:22</td><td>1.1 ft</td><td></td></tr>
      <tr><td>Tue Dec 04</td><td>02:00</td><td>3.4 ft</td><td>08:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Wed Dec 05</td><td>02:50</td><td>3.1 ft</td><td>09:02</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Thu Dec 06</td><td>03:40</td><td>2.9 ft</td><td>09:52</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Dec 07</td><td>04:30</td><td>2.8 ft</td><td>10:42</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Dec 08</td><td>05:20</td><td>2.9 ft</td><td>11:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 09</td><td>06:10</td><td>3.2 ft</td><td>12:22</td><td>1.5 ft</td><td></td></tr>
      <tr><td>Mon Dec 10</td><td>07:00</td><td>3.5 ft</td><td>13:12</td><td>1.3 ft</td><td></td></tr>
      <tr><td>Tue Dec 11</td><td>07:50</td><td>3.9 ft</td><td>14:02</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Dec 12</td><td>08:40</td><td>4.2 ft</td><td>14:52</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Thu Dec 13</td><td>09:30</td><td>4.5 ft</td><td>15:42</td><td>0.7 ft</td><td></td></tr>
      <tr><td>Fri Dec 14</td><td>10:20</td><td>4.6 ft</td><td>16:32</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Dec 15</td><td>11:10</td><td>4.5 ft</td><td>17:22</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 16</td><td>12:00</td><td>4.4 ft</td><td>18:12</td><td>0.7 ft</td><td>🌑</td></tr>
      <tr><td>Mon Dec 17</td><td>12:50</td><td>4.0 ft</td><td>19:02</td><td>0.9 ft</td><td></td></tr>
      <tr><td>Tue Dec 18</td><td>13:40</td><td>3.7 ft</td><td>19:52</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Dec 19</td><td>14:30</td><td>3.3 ft</td><td>20:42</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Thu Dec 20</td><td>15:20</td><td>3.0 ft</td><td>21:32</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Fri Dec 21</td><td>16:10</td><td>2.8 ft</td><td>22:22</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sat Dec 22</td><td>17:00</td><td>2.8 ft</td><td>23:12</td><td>1.7 ft</td><td></td></tr>
      <tr><td>Sun Dec 23</td><td>17:50</td><td>3.0 ft</td><td>00:02</td><td>1.6 ft</td><td></td></tr>
      <tr><td>Mon Dec 24</td><td>18:40</td><td>3.2 ft</td><td>00:52</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Tue Dec 25</td><td>19:30</td><td>3.6 ft</td><td>01:42</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Wed Dec 26</td><td>20:20</td><td>4.0 ft</td><td>02:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Thu Dec 27</td><td>21:10</td><td>4.3 ft</td><td>03:22</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Fri Dec 28</td><td>22:00</td><td>4.5 ft</td><td>04:12</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sat Dec 29</td><td>22:50</td><td>4.6 ft</td><td>05:02</td><td>0.6 ft</td><td></td></tr>
      <tr><td>Sun Dec 30</td><td>23:40</td><td>4.5 ft</td><td>05:52</td><td>0.7 ft</td><td>🌕</td></tr>
      <tr><td>Mon Dec 31</td><td>00:30</td><td>4.3 ft</td><td>06:42</td><td>0.8 ft</td><td></td></tr>
      <tr><td>Tue Jan 01</td><td>01:20</td><td>4.0 ft</td><td>07:32</td><td>1.0 ft</td><td></td></tr>
      <tr><td>Wed Jan 02</td><td>02:10</td><td>3.6 ft</td><td>08:22</td><td>1.2 ft</td><td></td></tr>
      <tr><td>Thu Jan 03</td><td>03:00</td><td>3.2 ft</td><td>09:12</td><td>1.4 ft</td><td></td></tr>
      <tr><td>Fri Jan 04</td><td>03:50</td><td>2.9 ft</td><td>10:02</td><td>1.6 ft</td><td></td></tr>
    </tbody>
  </table>
</div>
</main>
<script>
document.getElementById(''f'').oninput=e=>{const v=e.target.value.toLowerCase();document.querySelectorAll(''#t tbody tr'').forEach(r=>r.style.display=r.textContent.toLowerCase().includes(v)?'''':''none'')};
</script>
</body>
</html>
', 'public', '2026-11-30T15:33:00+00:00');
insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ('ed9a3d36-b5be-55ea-8a98-fbd20a6301e8', '6c783bc9-50d8-5b0b-aae2-0864375e342c', 'e47e2201-4e3e-5586-8d94-c6a4cb293c65', '9ae68257-0826-5d18-8ef5-bcecb81121ab', 'Purple header for the demo', true, true, '2026-11-30T15:10:00+00:00');
insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ('1632dd3b-4df0-5d2c-a94a-9c0b157d65e4', 'ed9a3d36-b5be-55ea-8a98-fbd20a6301e8', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '6c783bc9-50d8-5b0b-aae2-0864375e342c', '2026-11-30T15:11:00+00:00', true, '7e55cab4-288a-5455-bf62-215a8a68c911', '2026-11-30T15:11:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('f572ec92-b42b-5ec2-9208-783e843a6b47', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-24T20:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('f572ec92-b42b-5ec2-9208-783e843a6b47', '9b367d50-52c5-5e18-8215-df84c2d63a43', '2026-11-25T02:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('f572ec92-b42b-5ec2-9208-783e843a6b47', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-24T00:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('f572ec92-b42b-5ec2-9208-783e843a6b47', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-11-24T05:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('f572ec92-b42b-5ec2-9208-783e843a6b47', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-24T23:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('f572ec92-b42b-5ec2-9208-783e843a6b47', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-24T20:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('8e9d9e01-ed41-53c3-8d1d-b87ed84a44c2', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-11-24T04:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('8e9d9e01-ed41-53c3-8d1d-b87ed84a44c2', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-11-24T00:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('8e9d9e01-ed41-53c3-8d1d-b87ed84a44c2', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-24T06:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('0ed0862e-f01b-58a7-8cb8-5813be6bd622', '9b367d50-52c5-5e18-8215-df84c2d63a43', '2026-11-28T00:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('0ed0862e-f01b-58a7-8cb8-5813be6bd622', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-28T08:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('29ffb107-b870-5812-a5dd-0cdcc209a0c9', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-27T23:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('29ffb107-b870-5812-a5dd-0cdcc209a0c9', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-27T23:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('29ffb107-b870-5812-a5dd-0cdcc209a0c9', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-27T04:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('29ffb107-b870-5812-a5dd-0cdcc209a0c9', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-11-28T04:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('29ffb107-b870-5812-a5dd-0cdcc209a0c9', '9b367d50-52c5-5e18-8215-df84c2d63a43', '2026-11-27T23:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('29ffb107-b870-5812-a5dd-0cdcc209a0c9', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-27T01:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('c7c5d83c-ebfa-5d66-bb74-23bad399d8f3', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-12-10T05:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('c7c5d83c-ebfa-5d66-bb74-23bad399d8f3', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-12-09T01:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('698f8487-0c15-52b4-8c92-b4a61628b219', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-11-24T11:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('698f8487-0c15-52b4-8c92-b4a61628b219', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-23T20:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('698f8487-0c15-52b4-8c92-b4a61628b219', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-24T03:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('698f8487-0c15-52b4-8c92-b4a61628b219', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-23T04:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('698f8487-0c15-52b4-8c92-b4a61628b219', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-23T04:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('4a67a8ba-6014-5d24-892b-69ba2e068ecf', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-24T03:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('4a67a8ba-6014-5d24-892b-69ba2e068ecf', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-23T07:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('4a67a8ba-6014-5d24-892b-69ba2e068ecf', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-11-24T06:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('4a67a8ba-6014-5d24-892b-69ba2e068ecf', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-22T22:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('48659ff1-eebb-58e2-93e2-d87d5a3111cd', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-11-30T06:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('48659ff1-eebb-58e2-93e2-d87d5a3111cd', '9b367d50-52c5-5e18-8215-df84c2d63a43', '2026-11-29T20:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('48659ff1-eebb-58e2-93e2-d87d5a3111cd', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-29T07:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('48659ff1-eebb-58e2-93e2-d87d5a3111cd', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-29T19:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('2f0adb90-ab7c-509c-9711-8ded34d8a627', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-29T09:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('2f0adb90-ab7c-509c-9711-8ded34d8a627', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-30T06:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('2f0adb90-ab7c-509c-9711-8ded34d8a627', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-30T04:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('b826ba1c-346d-532a-b053-76149711f28d', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-26T22:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('b826ba1c-346d-532a-b053-76149711f28d', '9b367d50-52c5-5e18-8215-df84c2d63a43', '2026-11-27T07:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('b826ba1c-346d-532a-b053-76149711f28d', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-26T23:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('b826ba1c-346d-532a-b053-76149711f28d', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-27T07:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('b826ba1c-346d-532a-b053-76149711f28d', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-11-27T23:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('0b8c9ca4-5240-520e-9dfa-a53cbddd0302', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-12-05T02:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('92ec9017-ccdf-5791-aa88-567916cb50e2', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-30T16:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('92ec9017-ccdf-5791-aa88-567916cb50e2', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-29T20:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('92ec9017-ccdf-5791-aa88-567916cb50e2', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-30T01:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('92ec9017-ccdf-5791-aa88-567916cb50e2', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-11-30T01:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('92ec9017-ccdf-5791-aa88-567916cb50e2', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-29T23:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('92ec9017-ccdf-5791-aa88-567916cb50e2', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-11-29T16:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('92ec9017-ccdf-5791-aa88-567916cb50e2', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-11-30T00:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('92ec9017-ccdf-5791-aa88-567916cb50e2', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-12-01T04:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('992a0328-5c5b-5978-ab2e-a0b7828869dd', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-12-01T00:57:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('62aa6d3f-57ad-5dfa-9808-9e6215dd52ba', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-12-06T07:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('62aa6d3f-57ad-5dfa-9808-9e6215dd52ba', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-12-07T01:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('62aa6d3f-57ad-5dfa-9808-9e6215dd52ba', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-12-06T17:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('62aa6d3f-57ad-5dfa-9808-9e6215dd52ba', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-12-05T23:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('62aa6d3f-57ad-5dfa-9808-9e6215dd52ba', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-12-05T18:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('d9cf3d4f-ea8d-5377-9acb-d823d89304c6', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-12-06T02:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('d9cf3d4f-ea8d-5377-9acb-d823d89304c6', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-12-07T05:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('d9cf3d4f-ea8d-5377-9acb-d823d89304c6', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-12-05T15:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('d9cf3d4f-ea8d-5377-9acb-d823d89304c6', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-12-06T00:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('d9cf3d4f-ea8d-5377-9acb-d823d89304c6', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-12-06T02:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('d9cf3d4f-ea8d-5377-9acb-d823d89304c6', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-12-06T00:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('d9cf3d4f-ea8d-5377-9acb-d823d89304c6', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-12-06T21:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('d9cf3d4f-ea8d-5377-9acb-d823d89304c6', '9b367d50-52c5-5e18-8215-df84c2d63a43', '2026-12-07T06:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('3338dd4e-6736-553a-97b5-8ffe19765e13', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-11-29T01:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('3338dd4e-6736-553a-97b5-8ffe19765e13', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-11-29T06:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('3338dd4e-6736-553a-97b5-8ffe19765e13', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-28T15:48:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('4f8c29f2-5f69-5a5e-b03f-b4fff1a854ed', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-25T16:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('4f8c29f2-5f69-5a5e-b03f-b4fff1a854ed', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-11-25T20:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('4f8c29f2-5f69-5a5e-b03f-b4fff1a854ed', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-25T22:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('4f8c29f2-5f69-5a5e-b03f-b4fff1a854ed', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-25T18:39:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('db8e9276-cb14-5e6a-9fe4-634a8f22c10e', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-12-01T20:30:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('db8e9276-cb14-5e6a-9fe4-634a8f22c10e', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-12-01T12:30:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('db8e9276-cb14-5e6a-9fe4-634a8f22c10e', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-11-30T20:30:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('db8e9276-cb14-5e6a-9fe4-634a8f22c10e', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-12-01T07:30:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('db8e9276-cb14-5e6a-9fe4-634a8f22c10e', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-12-01T19:30:00+00:00');
insert into public.stars (published_id, user_id, created_at) values ('db8e9276-cb14-5e6a-9fe4-634a8f22c10e', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-30T20:30:00+00:00');
insert into public.follows (follower_id, followee_id, created_at) values ('6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('d1d38134-2e75-5fb1-92d9-f60ce4461472', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('d1d38134-2e75-5fb1-92d9-f60ce4461472', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('d1d38134-2e75-5fb1-92d9-f60ce4461472', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('d1d38134-2e75-5fb1-92d9-f60ce4461472', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('5f00da3e-80f4-50d5-91ae-e14defa871bd', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('5f00da3e-80f4-50d5-91ae-e14defa871bd', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('5f00da3e-80f4-50d5-91ae-e14defa871bd', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('5f00da3e-80f4-50d5-91ae-e14defa871bd', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('5dfe4086-4020-5394-bfbd-bdc0f139cb90', '9b367d50-52c5-5e18-8215-df84c2d63a43', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('5dfe4086-4020-5394-bfbd-bdc0f139cb90', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('5dfe4086-4020-5394-bfbd-bdc0f139cb90', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('5dfe4086-4020-5394-bfbd-bdc0f139cb90', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('1372a18c-277f-5074-adb9-b86269fd65dd', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('1372a18c-277f-5074-adb9-b86269fd65dd', '9b367d50-52c5-5e18-8215-df84c2d63a43', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('1372a18c-277f-5074-adb9-b86269fd65dd', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('1372a18c-277f-5074-adb9-b86269fd65dd', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('95dd3648-e523-58a1-8d36-4caa8c66069a', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('95dd3648-e523-58a1-8d36-4caa8c66069a', '9b367d50-52c5-5e18-8215-df84c2d63a43', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('95dd3648-e523-58a1-8d36-4caa8c66069a', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('95dd3648-e523-58a1-8d36-4caa8c66069a', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('a1c47eb7-2aff-5358-9113-353a2ba2db2d', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('a1c47eb7-2aff-5358-9113-353a2ba2db2d', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('a1c47eb7-2aff-5358-9113-353a2ba2db2d', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('a1c47eb7-2aff-5358-9113-353a2ba2db2d', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('9b367d50-52c5-5e18-8215-df84c2d63a43', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('9b367d50-52c5-5e18-8215-df84c2d63a43', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('9b367d50-52c5-5e18-8215-df84c2d63a43', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('9b367d50-52c5-5e18-8215-df84c2d63a43', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('59a5109e-5c07-533c-8a4e-00d58ebcfca8', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('59a5109e-5c07-533c-8a4e-00d58ebcfca8', 'a1c47eb7-2aff-5358-9113-353a2ba2db2d', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('59a5109e-5c07-533c-8a4e-00d58ebcfca8', '95dd3648-e523-58a1-8d36-4caa8c66069a', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('59a5109e-5c07-533c-8a4e-00d58ebcfca8', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('9ae68257-0826-5d18-8ef5-bcecb81121ab', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('9ae68257-0826-5d18-8ef5-bcecb81121ab', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('9ae68257-0826-5d18-8ef5-bcecb81121ab', '08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('9ae68257-0826-5d18-8ef5-bcecb81121ab', '5dfe4086-4020-5394-bfbd-bdc0f139cb90', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', 'd1d38134-2e75-5fb1-92d9-f60ce4461472', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('08d5c3c5-e8d6-5a0f-b322-3e9c44e2e1c8', '59a5109e-5c07-533c-8a4e-00d58ebcfca8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '6e065d92-1d69-5a70-b3e1-ce3e92a157e8', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '5f00da3e-80f4-50d5-91ae-e14defa871bd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '1372a18c-277f-5074-adb9-b86269fd65dd', '2026-11-30T21:00:00+00:00') on conflict do nothing;
insert into public.follows (follower_id, followee_id, created_at) values ('4ffec3d6-07e9-5312-9c5f-65e9c723cd37', '9ae68257-0826-5d18-8ef5-bcecb81121ab', '2026-11-30T21:00:00+00:00') on conflict do nothing;
commit;
