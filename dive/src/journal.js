import * as T from 'three';

// Entries come from a fictional municipal diver's notebook. Meshes are
// borrowed from the district currently in memory and released with it.
const entries = [
  [
    'Humpback',
    'Above the roofs',
    'The calf still fits between the telephone lines. Next year they’ll both have to swim above the towers.',
    17.1,
    -1.08,
    0.08,
    1.16,
  ],
  [
    'Reef shark',
    'Open crossings',
    'The little sharks leave their patrol when they hear a pulse. You can swim past them. It’s the things with the bright eyes that hunt divers.',
    5.2,
    -0.5,
    0.05,
    -1.24,
  ],
  [
    'Hawksbill turtle',
    'Warm windows',
    'I watched one circle an upstairs window for an hour. Someone inside was tracing its path with a finger.',
    3.06,
    0.15,
    0.39,
    1.02,
  ],
  [
    'Glass squid',
    'Cable runs',
    'Watch for pinpricks of cold light between the cables. The long arms stream behind it when it moves.',
    4.96,
    -0.76,
    0.15,
    -1.32,
  ],
  [
    'Ribbon eel',
    'Pipe beds',
    'Count the gold ridges as it passes. The lines of light are easier to follow than the head.',
    6.02,
    -2.05,
    0.1,
    1.4,
  ],
  [
    'Reef octopus',
    'Low among the rocks',
    'Where the municipal road meets the reef, look down. Eight arms can hide quite easily among the sea fans.',
    3.36,
    0,
    0.43,
    0.73,
  ],
  [
    'Shore crab',
    'Street level',
    'The lowest residents of Bell Street. Stoop over the paving stones to make out their tracks.',
    1.79,
    0,
    0.33,
    0.24,
  ],
  [
    'Butterflyfish',
    'Shallow gardens',
    'These little bands of gold disappear when you burst through a school. Go quiet and let one pass across your visor.',
    1.16,
    -0.04,
    0.075,
    -1.19,
  ],
  [
    'Manta ray',
    'High over the street',
    'The wide wings cast shadows like a passing sail. The whole shoal turns when a hunter approaches.',
    6.28,
    -0.55,
    0.56,
    0.34,
  ],
  [
    'Stinger',
    'Hazard · One pulse',
    'Leave space beneath the bell. Its filaments hang almost three metres below the light. A single sting tears a seal and costs seven seconds of air.',
    3.87,
    0,
    0.04,
    0.35,
  ],
  [
    'Raker',
    'Hunter · One pulse',
    'It hears a burst swim from across a street. Face the red arc, wait for the reticle to turn coral and pulse the visor. A bite costs one seal and thirteen seconds.',
    9.1,
    -1.51,
    0.15,
    0.78,
  ],
  [
    'Lantern maw',
    'Hunter · Two pulses',
    'It can find the glow of your suit. Go quiet to dim it. Break its shell with a pulse, then catch it again before it turns away.',
    9.45,
    -1.26,
    0.085,
    -0.91,
  ],
];
export const studySpecies = entries.slice(0, 9).map((entry) => entry[0]);
export function entriesFor(s) {
  return entries.filter((a) => s.models.has(a[0]));
}
export function mountSpecimen(world, s, entry, host, still) {
  const [name, , , , centre, elevation, initial] = entry;
  const source = s.models.get(name);
  const { renderer, material, uniforms } = world;
  const canvas = renderer.domElement;
  const scene = new T.Scene(),
    camera = new T.PerspectiveCamera(33, 1, 0.01, 90);
  scene.background = new T.Color(0x000000);
  const shader = new T.ShaderMaterial({
    uniforms: {
      ...uniforms,
      time: { value: 0 },
      day: { value: 1.35 },
      density: { value: 0.018 },
      water: { value: new T.Vector3(0.022, 0.054, 0.066) },
      lamp: { value: 1.5 },
      burst: { value: 0 },
      eyeDir: { value: new T.Vector3(0, 0, -1) },
      sweep: { value: -10 },
      sunMatrix: { value: new T.Matrix4().makeTranslation(4, 4, 4) },
    },
    vertexShader: material.vertexShader,
    fragmentShader: material.fragmentShader,
    side: T.DoubleSide,
  });
  const model = new T.Mesh(source.geometry, shader);
  const orbit = new T.Group();
  scene.add(orbit);
  orbit.add(model);
  const size = entry[3];
  model.scale.setScalar(3.95 / size);
  model.position.z = -centre * model.scale.x;
  if (name === 'Stinger') model.position.y = 1.1;
  if (name === 'Shore crab') model.position.y = -0.55;
  if (name === 'Reef octopus') model.position.y = -0.47;
  camera.position.z = 8.5;
  host.appendChild(canvas);
  let azimuth = initial,
    pitch = elevation,
    last = 0,
    elapsed = 0,
    grab = null;
  function resize() {
    const { width, height } = host.getBoundingClientRect();
    if (!width || !height) return;
    camera.aspect = width / height;
    camera.position.z = 8.5 / Math.min(1, camera.aspect);
    camera.updateProjectionMatrix();
    renderer.setSize(width, height, false);
  }
  resize();
  const down = (e) => {
    grab = [e.clientX, e.clientY];
    host.setPointerCapture(e.pointerId);
  };
  const move = (e) => {
    if (!grab) return;
    azimuth += (e.clientX - grab[0]) * 0.012;
    pitch = Math.max(-1.4, Math.min(1.4, pitch + (e.clientY - grab[1]) * 0.012));
    grab = [e.clientX, e.clientY];
  };
  const up = () => {
    grab = null;
  };
  host.onpointerdown = down;
  host.onpointermove = move;
  host.onpointerup = host.onpointercancel = up;
  return {
    resize,
    frame(now) {
      const dt = last ? Math.min(0.1, (now - last) / 1000) : 0;
      last = now;
      if (!still) {
        elapsed += dt;
        if (!grab) azimuth += dt * 0.19;
      }
      shader.uniforms.time.value = elapsed;
      orbit.rotation.set(pitch, azimuth, 0.03 * Math.sin(elapsed * 1.3), 'XYZ');
      renderer.render(scene, camera);
    },
    release() {
      shader.dispose();
      document.body.prepend(canvas);
    },
  };
}
