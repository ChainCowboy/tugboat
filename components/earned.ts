'use client';
import { useEffect, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { BADGES, type Stats } from './Profile';

/** Someone's stats, with their inspector's log folded in, and the set of pennants they fly. */
export function useEarned(userId: string | null | undefined) {
  const [stats, setStats] = useState<Stats | null>(null);
  useEffect(() => {
    if (!configured || !userId) return;
    Promise.all([sb().rpc('profile_stats', { p_user: userId }), sb().rpc('inspector_log', { p_user: userId })]).then(([s, il]) => {
      const st = ((s.data as Stats[]) ?? [])[0] ?? null;
      const log = (il.data as { captain_stars: number }[]) ?? [];
      setStats(st && { ...st, inspections: log.length, top_captain_stars: log.reduce((m, x) => Math.max(m, x.captain_stars), 0) });
    });
  }, [userId]);
  const earned = new Set(stats ? BADGES.filter((b) => b.earned(stats)).map((b) => b.id) : []);
  return { stats, earned };
}
