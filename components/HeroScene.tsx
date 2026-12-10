'use client';
/**
 * The home page's moving picture: the tug towing its cargo ship through the swell, clouds drifting over,
 * gulls flapping past, a sailboat on the horizon, the sun twinkling and light glinting on the water.
 * All pixel art and plain CSS animation; it holds still for anyone who has asked for less motion.
 */
export function HeroScene() {
  return (
    <div className="scene" role="img" aria-label="A tugboat towing a container ship across a sunny, rolling sea">
      <div className="scene-sun"><i className="rays" /><i className="disc" /></div>
      <i className="scene-spark s1" /><i className="scene-spark s2" />
      <i className="scene-gull g1" /><i className="scene-gull g2" /><i className="scene-gull g3" />
      <i className="scene-sail" />
      <div className="scene-sea back" />
      <div className="scene-boats" />
      <div className="scene-sea front" />
      <i className="scene-glint gl1" /><i className="scene-glint gl2" /><i className="scene-glint gl3" /><i className="scene-glint gl4" />
    </div>
  );
}

/** Clouds drifting across the whole top of the page, behind everything. */
export function DriftingSky() {
  return (
    <div className="sky-drift" aria-hidden>
      <i className="dc c1" /><i className="dc c2" /><i className="dc c3" /><i className="dc c4" /><i className="dc c5" />
    </div>
  );
}
