'use client';
import { createContext, useCallback, useContext, useEffect, useRef, useState, type ReactNode, type RefObject } from 'react';
import { sb, configured } from '@/lib/supabase';

// ---------------------------------------------------------------------------
// time
// ---------------------------------------------------------------------------
export const ago = (t?: string | null) => {
  if (!t) return '';
  const m = Math.round((Date.now() - new Date(t).getTime()) / 60000);
  return m < 1 ? 'just now' : m < 60 ? `${m}m ago` : m < 1440 ? `${Math.round(m / 60)}h ago` : `${Math.round(m / 1440)}d ago`;
};
export const dur = (t?: string | null) => {
  if (!t) return '';
  const m = Math.max(0, Math.round((Date.now() - new Date(t).getTime()) / 60000));
  return m < 60 ? `${m}m` : `${Math.floor(m / 60)}h ${String(m % 60).padStart(2, '0')}m`;
};
export const pad2 = (n: number) => String(n).padStart(2, '0');
/** Elapsed time as a stopwatch: 0:07, 3:42, 1:02:10. */
export const clock = (t?: string | number | null) => {
  if (!t) return '';
  const s = Math.max(0, Math.floor((Date.now() - (typeof t === 'number' ? t : new Date(t).getTime())) / 1000));
  const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), x = s % 60;
  return h ? `${h}:${pad2(m)}:${pad2(x)}` : `${m}:${pad2(x)}`;
};
export const prettyModel = (m?: string | null) =>
  !m ? '—' : m.replace(/^claude-/, '').replace(/-(\d+)-(\d+).*$/, ' $1.$2').replace(/^\w/, (c) => c.toUpperCase());

/** Re-render every `ms` so "3m ago" style labels stay true. */
export function useTick(ms = 30000) {
  const [, set] = useState(0);
  useEffect(() => {
    if (!ms) return; // 0: don't tick
    const t = setInterval(() => set((n) => n + 1), ms);
    return () => clearInterval(t);
  }, [ms]);
}

// ---------------------------------------------------------------------------
// who am I, and names for ids
// ---------------------------------------------------------------------------
export type Me = { id: string; name: string; handle: string; avatar: string | null; guest?: boolean } | null;
const MeCtx = createContext<Me>(null);
export const useMe = () => useContext(MeCtx);

// Guests (visitors with an automatic guest pass) can look around and play; anything else asks them to sign in.
// guestBlocked('chat') returns true, and shows the ask, when the person is a guest: call it first in any action.
let isGuestNow = false;
let askSignIn: ((what: string) => void) | null = null;
export function guestBlocked(what: string) {
  if (!isGuestNow) return false;
  askSignIn?.(what);
  return true;
}
export const signInHref = () => (typeof window === 'undefined' ? '/login' : `/login?next=${encodeURIComponent(window.location.pathname + window.location.search)}`);

export type Person = { name: string; handle: string | null; avatar: string | null };
const nameCache = new Map<string, string>();
const personCache = new Map<string, Person>();
const listeners = new Set<() => void>();
const pending = new Set<string>();
let flushTimer: ReturnType<typeof setTimeout> | null = null;
function requestNames(ids: (string | null | undefined)[]) {
  for (const id of ids) if (id && !nameCache.has(id)) pending.add(id);
  if (!pending.size || flushTimer || !configured) return;
  flushTimer = setTimeout(async () => {
    const batch = [...pending];
    pending.clear();
    flushTimer = null;
    const { data } = await sb().from('profiles').select('id, display_name, handle, avatar_url').in('id', batch);
    for (const p of data ?? []) {
      nameCache.set(p.id, p.display_name || 'Someone');
      personCache.set(p.id, { name: p.display_name || 'Someone', handle: p.handle, avatar: p.avatar_url });
    }
    for (const id of batch) if (!nameCache.has(id)) nameCache.set(id, 'Someone');
    listeners.forEach((l) => l());
  }, 30);
}
/** Name, handle and photo for each id, fetched in batches and cached. */
export function usePeople(ids: (string | null | undefined)[]) {
  const [, force] = useState(0);
  useEffect(() => {
    const l = () => force((n) => n + 1);
    listeners.add(l);
    return () => void listeners.delete(l);
  }, []);
  requestNames(ids);
  return (id?: string | null): Person => (id && personCache.get(id)) || { name: id ? '…' : 'Someone', handle: null, avatar: null };
}

export function Avatar({ p, size = 32 }: { p: Person; size?: number }) {
  const initials = p.name.split(/\s+/).map((w) => w[0]).join('').slice(0, 2).toUpperCase();
  return (
    <span className="avatar" style={{ width: size, height: size, fontSize: size * 0.38 }}>
      {p.avatar ? <img src={p.avatar} alt="" referrerPolicy="no-referrer" /> : initials || '·'}
    </span>
  );
}

export function useNames(ids: (string | null | undefined)[]) {
  const [, force] = useState(0);
  const me = useMe();
  useEffect(() => {
    const l = () => force((n) => n + 1);
    listeners.add(l);
    return () => void listeners.delete(l);
  }, []);
  requestNames(ids);
  return (id?: string | null) => (!id ? 'Someone' : id === me?.id ? 'You' : nameCache.get(id) ?? '…');
}

// ---------------------------------------------------------------------------
// toast + modal
// ---------------------------------------------------------------------------
type UI = { toast: (t: string) => void; modal: (node: ReactNode | null) => void };
const UICtx = createContext<UI>({ toast: () => {}, modal: () => {} });
export const useUI = () => useContext(UICtx);

// ---------------------------------------------------------------------------
// keyboard: one listener per component, ignored while typing
// ---------------------------------------------------------------------------
export function useKeys(map: Record<string, (e: KeyboardEvent) => void>, deps: unknown[] = []) {
  const ref = useRef(map);
  ref.current = map;
  useEffect(() => {
    const on = (e: KeyboardEvent) => {
      const t = e.target as HTMLElement;
      if (t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA' || t.isContentEditable)) return;
      if (e.metaKey || e.ctrlKey || e.altKey) return;
      if (document.querySelector('.modal') && e.key !== 'Escape') return;
      const k = e.key.length === 1 ? e.key.toLowerCase() : e.key;
      const fn = ref.current[k];
      if (fn) {
        e.preventDefault();
        fn(e);
      }
    };
    window.addEventListener('keydown', on);
    return () => window.removeEventListener('keydown', on);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps);
}

// ---------------------------------------------------------------------------
// providers
// ---------------------------------------------------------------------------
export function Providers({ children }: { children: ReactNode }) {
  const [me, setMe] = useState<Me>(null);
  const [toastText, setToast] = useState('');
  const [modalNode, setModal] = useState<ReactNode | null>(null);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

  useEffect(() => {
    if (!configured) return;
    const load = async () => {
      let { data } = await sb().auth.getUser();
      if (!data.user && !window.location.pathname.startsWith('/login') && !window.location.pathname.startsWith('/auth')) {
        // Not signed in: hand out a guest pass so they can watch and play. If guest passes are switched off, fall back
        // to the sign-in page as before.
        const { error } = await sb().auth.signInAnonymously();
        if (error) { window.location.replace(signInHref()); return; }
        ({ data } = await sb().auth.getUser());
      }
      if (!data.user) { isGuestNow = false; setMe(null); return; }
      const guest = !!(data.user as { is_anonymous?: boolean }).is_anonymous;
      isGuestNow = guest;
      const { data: p } = await sb().from('profiles').select('display_name, handle, avatar_url').eq('id', data.user.id).maybeSingle();
      nameCache.set(data.user.id, p?.display_name ?? 'You');
      personCache.set(data.user.id, { name: p?.display_name ?? 'You', handle: p?.handle ?? null, avatar: p?.avatar_url ?? null });
      setMe({ id: data.user.id, name: p?.display_name ?? data.user.email ?? 'You', handle: p?.handle ?? '', avatar: p?.avatar_url ?? null, guest });
    };
    load();
    const { data: sub } = sb().auth.onAuthStateChange((ev) => { if (ev === 'SIGNED_IN' || ev === 'SIGNED_OUT' || ev === 'USER_UPDATED') load(); });
    return () => sub.subscription.unsubscribe();
  }, []);

  useEffect(() => {
    askSignIn = (what: string) => setModal(
      <div className="guest-ask">
        <span className="guest-ask-icon" aria-hidden>⚓</span>
        <h3>Sign in to {what}</h3>
        <p className="note" style={{ margin: 0 }}>Looking around and playing are free. Building, crews and chat need an account: it takes ten seconds with Google or your email.</p>
        <div style={{ display: 'flex', gap: 8 }}>
          <a className="btn pri" href={signInHref()}>Sign in <kbd>⏎</kbd></a>
          <button className="btn" onClick={() => setModal(null)}>Keep looking <kbd>Esc</kbd></button>
        </div>
      </div>,
    );
    return () => { askSignIn = null; };
  }, []);

  const toast = useCallback((t: string) => {
    setToast(t);
    if (timer.current) clearTimeout(timer.current);
    timer.current = setTimeout(() => setToast(''), 2600);
  }, []);

  // Every button can carry its own key: give it data-key="v" and show <kbd>V</kbd>. Pressing the key clicks the first
  // visible, enabled one (inside the open dialog if there is one), unless a page's own shortcuts already took the key.
  useEffect(() => {
    const on = (e: KeyboardEvent) => {
      if (e.metaKey || e.ctrlKey || e.altKey) return;
      const t = e.target as HTMLElement;
      if (t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA' || t.tagName === 'SELECT' || t.isContentEditable)) return;
      const k = e.key.length === 1 ? e.key.toLowerCase() : e.key;
      setTimeout(() => {
        if (e.defaultPrevented) return;
        const scope: ParentNode = document.querySelector('.modal') ?? document;
        const hit = [...scope.querySelectorAll<HTMLElement>(`[data-key="${CSS.escape(k)}"]`)]
          .find((el) => el.offsetParent !== null && !(el as HTMLButtonElement).disabled);
        if (hit) hit.click();
      }, 0);
    };
    window.addEventListener('keydown', on);
    return () => window.removeEventListener('keydown', on);
  }, []);

  useEffect(() => {
    if (!modalNode) return;
    const esc = (e: KeyboardEvent) => e.key === 'Escape' && setModal(null);
    window.addEventListener('keydown', esc);
    return () => window.removeEventListener('keydown', esc);
  }, [modalNode]);

  return (
    <MeCtx.Provider value={me}>
      <UICtx.Provider value={{ toast, modal: setModal }}>
        {children}
        {modalNode && (
          <div className="modal" onMouseDown={(e) => e.target === e.currentTarget && setModal(null)}>
            <div className="card" role="dialog" aria-modal="true">{modalNode}</div>
          </div>
        )}
        {toastText && <div className="toast" role="status">{toastText}</div>}
      </UICtx.Provider>
    </MeCtx.Provider>
  );
}

export function NotConfigured() {
  return (
    <div className="empty">
      <h2>Tugboat isn&apos;t connected to Supabase yet</h2>
      <p>Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY in Vercel, then redeploy. The README walks through it.</p>
    </div>
  );
}

/**
 * Keeps a feed in step without yanking the reader. A new message brings you to it only if you were
 * already caught up at the bottom, and Claude's answer lands with its first line at the top of the
 * view, so you read down through it yourself. If you've scrolled up to read, nothing moves.
 */
export function useFeedScroll(box: RefObject<HTMLDivElement | null>, key: unknown[], reset: unknown[] = []) {
  const caughtUp = useRef(true);
  useEffect(() => {
    const el = box.current;
    if (!el) return;
    const onScroll = () => { caughtUp.current = el.scrollHeight - el.scrollTop - el.clientHeight < 80; };
    el.addEventListener('scroll', onScroll, { passive: true });
    return () => el.removeEventListener('scroll', onScroll);
  }, [box, ...reset]);
  // Opening a feed (or switching tabs) starts you at the latest message, top first.
  useEffect(() => { caughtUp.current = true; }, reset);
  useEffect(() => {
    const el = box.current;
    if (!el || !caughtUp.current) return;
    const entries = el.querySelectorAll<HTMLElement>('.entry');
    const last = entries[entries.length - 1];
    if (!last) { el.scrollTo({ top: el.scrollHeight }); return; }
    // Top of the latest message, a little breathing room above it; never further than the bottom.
    const top = last.getBoundingClientRect().top - el.getBoundingClientRect().top + el.scrollTop - 12;
    const target = Math.min(Math.max(top, 0), el.scrollHeight - el.clientHeight);
    if (target > el.scrollTop + 2) el.scrollTo({ top: target, behavior: 'smooth' });
    // If the whole message fits, you're still caught up; if it runs past the view, you're now reading it.
    caughtUp.current = el.scrollHeight - target - el.clientHeight < 80;
  }, key);
}

/** Stop streaming (end your live session), after a quick confirm. */
export function useStopStreaming() {
  const { modal, toast } = useUI();
  return (sessionId: string, after?: () => void) =>
    modal(
      <>
        <h3>Cast off?</h3>
        <p className="note" style={{ margin: 0 }}>Your tug detaches and streaming stops. Claude keeps working as normal; Tugboat just stops showing it. Your prompts, artifacts and anything you launched stay on record.</p>
        <div style={{ display: 'flex', gap: 8 }}>
          <button className="btn pri" autoFocus onClick={async () => {
            await sb().from('sessions').update({ live: false, ended_at: new Date().toISOString() }).eq('id', sessionId);
            modal(null); toast('Cast off. Your tug is detached.'); after?.();
          }}>Cast off <kbd>⏎</kbd></button>
          <button className="btn" onClick={() => modal(null)}>Keep going <kbd>Esc</kbd></button>
        </div>
      </>,
    );
}

// ---------------------------------------------------------------------------
// Rate of travel: prompts per hour on the line, the app's speedometer
// ---------------------------------------------------------------------------
export const pph = (prompts: number, ms: number) => (prompts && ms > 0 ? prompts / Math.max(ms / 3600e3, 1 / 6) : 0);
const fmtRate = (r: number) => (r >= 10 ? Math.round(r).toString() : r.toFixed(1));

export function Rate({ value, label = 'rate of travel', live }: { value: number; label?: string; live?: boolean }) {
  return (
    <span className={`rate ${live ? 'live-rate' : ''}`} title="Rate of travel: prompts per hour on the line">
      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true"><path d="M4 16a8 8 0 0 1 16 0M12 16l4-5M4 20h16" /></svg>
      <b>{fmtRate(value)}</b> PPH <span className="rate-lbl">{label}</span>
    </span>
  );
}

/** Prompts per hour from the database: over recent days, and right now (the last hour). */
export function useRate(scope: { build?: string | null; swarm?: string | null; user?: string | null; days?: number }) {
  const [r, setR] = useState<{ avg: number; now: number; prompts: number } | null>(null);
  const key = `${scope.build ?? ''}|${scope.swarm ?? ''}|${scope.user ?? ''}|${scope.days ?? 30}`;
  useEffect(() => {
    if (!configured || (!scope.build && !scope.swarm && !scope.user)) return;
    let gone = false;
    const get = async () => {
      const { data } = await sb().rpc('rate_of_travel', { p_build: scope.build ?? null, p_swarm: scope.swarm ?? null, p_user: scope.user ?? null, p_days: scope.days ?? 30 });
      const row = (data as { prompts: number; helm_seconds: number; last_hour: number }[] | null)?.[0];
      if (!gone && row) setR({ avg: pph(Number(row.prompts), Number(row.helm_seconds) * 1000), now: Number(row.last_hour), prompts: Number(row.prompts) });
    };
    get();
    const t = setInterval(get, 60000);
    return () => { gone = true; clearInterval(t); };
  }, [key]); // eslint-disable-line react-hooks/exhaustive-deps
  return r;
}
