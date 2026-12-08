export const PAPER: string = '#F6F3EA';
export const CARD: string = '#FFFDF7';
export const INK: string = '#263E38';
export const MUTED: string = '#7D8478';
export const GREEN: string = '#294F46';
export const LINE: string = '#E3E3D7';
export const GOLD: string = '#DDB575';

export function sceneResource(name: string): Resource {
  if (name === 'cover') return $r('app.media.scene_cover');
  if (name === 'station') return $r('app.media.scene_station');
  if (name === 'street') return $r('app.media.scene_street');
  if (name === 'teahouse') return $r('app.media.scene_teahouse');
  if (name === 'archive') return $r('app.media.scene_archive');
  if (name === 'tunnel') return $r('app.media.scene_tunnel');
  if (name === 'dawn') return $r('app.media.scene_dawn');
  return $r('app.media.scene_lighthouse');
}

function iconResource(name: string): Resource {
  if (name === 'journey') return $r('app.media.icon_journey');
  if (name === 'clue') return $r('app.media.icon_clue');
  if (name === 'people') return $r('app.media.icon_people');
  if (name === 'archive') return $r('app.media.icon_archive');
  if (name === 'arrow') return $r('app.media.icon_arrow');
  if (name === 'back') return $r('app.media.icon_back');
  if (name === 'clock') return $r('app.media.icon_clock');
  if (name === 'check') return $r('app.media.icon_check');
  if (name === 'lock') return $r('app.media.icon_lock');
  if (name === 'letter') return $r('app.media.icon_letter');
  if (name === 'ticket') return $r('app.media.icon_ticket');
  if (name === 'photo') return $r('app.media.icon_photo');
  if (name === 'news') return $r('app.media.icon_news');
  if (name === 'voice') return $r('app.media.icon_voice');
  if (name === 'key') return $r('app.media.icon_key');
  if (name === 'book') return $r('app.media.icon_book');
  if (name === 'tape') return $r('app.media.icon_tape');
  if (name === 'map') return $r('app.media.icon_map');
  if (name === 'pin') return $r('app.media.icon_pin');
  if (name === 'star') return $r('app.media.icon_star');
  if (name === 'settings') return $r('app.media.icon_settings');
  if (name === 'close') return $r('app.media.icon_close');
  if (name === 'replay') return $r('app.media.icon_replay');
  return $r('app.media.icon_light');
}

@Component
export struct StoryIcon {
  @Prop name: string = 'light';
  @Prop iconSize: number = 22;
  @Prop color: string = GREEN;
  build() {
    Image(iconResource(this.name)).width(this.iconSize).height(this.iconSize).fillColor(this.color)
      .draggable(false).accessibilityLevel('no')
  }
}
