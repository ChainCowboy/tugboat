'use client';
/**
 * Change your profile picture: upload a photo (cropped square and shrunk to 320px in the browser before it leaves your
 * computer) or pick one of the pixel portraits. Saves straight to your profile.
 */
import { useRef, useState } from 'react';
import { sb } from '@/lib/supabase';
import { Avatar, useUI, type Person } from './ui';

const FACES = ["ada", "aiko", "amara", "bea", "ben", "caleb", "cole", "dante", "dev", "eli", "felix", "greta", "hana", "ike", "ines", "iris", "jay", "jules", "june", "kai", "kofi", "lena", "lila", "luca", "mara", "maya", "mo", "nell", "nina", "noah", "omar", "oscar", "pia", "priya", "quinn", "rafa", "ravi", "rosa", "sam", "sofia", "sven", "tariq", "tess", "theo", "vera", "wren", "yuki", "zoe"];

/** Crop the middle square of an image and draw it at 320×320, as a JPEG. */
async function square(file: File): Promise<Blob> {
  const img = await createImageBitmap(file);
  const s = Math.min(img.width, img.height), out = 320;
  const c = document.createElement('canvas'); c.width = out; c.height = out;
  const g = c.getContext('2d')!;
  g.imageSmoothingQuality = 'high';
  g.drawImage(img, (img.width - s) / 2, (img.height - s) / 2, s, s, 0, 0, out, out);
  return new Promise((res, rej) => c.toBlob((b) => (b ? res(b) : rej(new Error('encode'))), 'image/jpeg', 0.88));
}

export default function PhotoPicker({ userId, who, current, onChange }: { userId: string; who: Person; current: string | null; onChange: (url: string | null) => void }) {
  const { toast } = useUI();
  const [url, setUrl] = useState(current);
  const [busy, setBusy] = useState(false);
  const [faces, setFaces] = useState(false);
  const input = useRef<HTMLInputElement>(null);
  const save = async (next: string | null) => {
    const { error } = await sb().from('profiles').update({ avatar_url: next }).eq('id', userId);
    if (error) return toast('Couldn’t save your picture');
    setUrl(next); onChange(next); toast('Looking sharp ⚓');
  };
  const upload = async (f: File | undefined) => {
    if (!f) return;
    if (!/^image\//.test(f.type)) return toast('Pick an image file');
    if (f.size > 15 * 1024 * 1024) return toast('That image is over 15 MB');
    setBusy(true);
    try {
      const blob = await square(f);
      const path = `${userId}/${Date.now()}.jpg`;
      const { error } = await sb().storage.from('avatars').upload(path, blob, { contentType: 'image/jpeg', upsert: true, cacheControl: '31536000' });
      if (error) { toast(/bucket|not found/i.test(error.message) ? 'Photos need a database update: run 20261212200000_avatars.sql in the Supabase SQL editor' : 'Couldn’t upload that'); return; }
      await save(sb().storage.from('avatars').getPublicUrl(path).data.publicUrl);
    } catch { toast('Couldn’t read that image'); } finally { setBusy(false); if (input.current) input.current.value = ''; }
  };
  return (
    <div className="photo-pick">
      <Avatar p={{ ...who, avatar: url }} size={88} />
      <div className="photo-pick-acts">
        <span className="lbl">Profile picture</span>
        <span style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
          <button type="button" className="btn sm pri" disabled={busy} onClick={() => input.current?.click()}>{busy ? 'Uploading…' : 'Upload a photo'}</button>
          <button type="button" className="btn sm" onClick={() => setFaces((v) => !v)} aria-expanded={faces}>Pick a pixel portrait</button>
          {url && <button type="button" className="btn sm ghost" onClick={() => save(null)}>Remove</button>}
        </span>
        <input ref={input} type="file" accept="image/*" hidden onChange={(e) => upload(e.target.files?.[0])} />
      </div>
      {faces && (
        <div className="photo-faces">
          {FACES.map((f) => (
            <button type="button" key={f} className={url === `/art/faces/${f}.svg` ? 'on' : ''} onClick={() => save(`/art/faces/${f}.svg`)} aria-label={`Portrait ${f}`}>
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src={`/art/faces/${f}.svg`} alt="" width={44} height={44} />
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
