// Metres relative to the district floor. North is -Z. The route ends at the bell.
export const districts = [
  {
    name: 'Bell Street',
    depth: 32,
    water: [0.072, 0.219, 0.247],
    mist: 0.033,
    light: 1,
    seed: 419,
    log: [
      -6,
      5,
      -37,
      'Night duty',
      'I counted six lit windows before the line failed. This morning I counted seven. The new one is in the road.',
    ],
    story:
      'The intake failed at 03:17. Two relays went dark. I can hear the families knocking through the air pipes. Get the line open before their ceilings disappear.',
    hazard: 'Rakers patrol the main road. They follow noise. Go quiet when the fish scatter.',
    spawn: [0, 8, 83],
    bell: [6, 11, 60],
    jobs: [
      [
        'relay',
        'West relay',
        -39,
        6,
        26,
        'Bridge the relay',
        'The needle is live. A woman in 6B taps twice. Take only what you need.',
      ],
      [
        'relay',
        'East relay',
        45,
        11,
        -39,
        'Bridge the relay',
        'The second line opens. Something huge is swimming up the cable.',
      ],
      ['exit', 'Street bell', 6, 11, 60, 'Ring the bell'],
    ],
    homes: [
      [-13, 6, 62, '6B', 'Mara'],
      [-51, 5, 4, '8A', 'Ivo'],
      [-16, 8, -27, '2C', 'Lena'],
      [32, 7, -30, '7F', 'Lev'],
      [48, 6, 8, '3A', 'Mina'],
      [16, 5, 30, '9E', 'Ari'],
    ],
    hunters: [
      [-12, 9, -5, 32],
      [2.7, 8, 52, 22],
      [4, 12, -38, 26, 1],
      [0, 9, 40, 26, 2],
    ],
    stings: 4,
  },
  {
    name: 'The Cable Gardens',
    depth: 53,
    water: [0.031, 0.217, 0.206],
    mist: 0.043,
    light: 0.78,
    seed: 4122,
    log: [
      -1,
      12,
      -14,
      'Nursery',
      'The little ones kept telling me there was a ceiling under the floor. Today a hand cleared the silt from underneath.',
    ],
    story:
      'The nursery survived on a backup line. Kelp has pulled the three feeder valves out of sync. Open them from the deep end up. An open valve wakes everything near the pipe.',
    hazard:
      'Stay away from luminous jellyfish. Their filaments tear the suit. Cross the tidal current between pulses.',
    spawn: [1, 11, 85],
    bell: [-8, 10, 61],
    current: 1.7,
    jobs: [
      [
        'valve',
        'Intake A',
        42,
        3,
        21,
        'Match the pressure',
        'The pressure returns. Your gauge ticks like a watch.',
      ],
      [
        'valve',
        'Intake B',
        12,
        7,
        -70,
        'Match the pressure',
        'A child is counting backwards in the pipe.',
      ],
      [
        'valve',
        'Intake C',
        -62,
        15,
        -13,
        'Match the pressure',
        'The nursery lights come on. A second row of lights moves against the current.',
      ],
      ['exit', 'Garden bell', -8, 10, 61, 'Ring the bell'],
    ],
    homes: [
      [18, 8, 46, '1G', 'Kit'],
      [61, 5, 3, '2G', 'Edda'],
      [26, 9, -41, '3G', 'Sela'],
      [-7, 4, -65, '4G', 'Jonas'],
      [-44, 11, -32, '5G', 'Nia'],
      [-52, 8, 15, '6G', 'Vera'],
      [-25, 7, 58, '7G', 'Nico'],
    ],
    hunters: [
      [14, 10, -6, 37],
      [-37, 8, -40, 28],
      [0, 10, 43, 25],
      [2, 11, -48, 21, 1],
      [-4, 7, -24, 17, 2],
      [1, 8, 48, 20, 3],
    ],
    stings: 16,
  },
  {
    name: 'Saint Orra',
    depth: 71,
    water: [0.045, 0.139, 0.21],
    mist: 0.046,
    light: 0.62,
    seed: 762,
    log: [
      48,
      5,
      43,
      'A second choir',
      'We rang the bells for the dead. A second set answered, one beat late. The night the pump reversed, they answered first.',
    ],
    story:
      'The parish recorded its last distress call on three hydrophones. Retrieve the notes and play them back at the bell. The keeper heard her own funeral through these pipes.',
    hazard:
      'Lantern maws sense your suit. Swim silently to dim the suit. Two pulses will break through their shells. The hydrophones transmit a different code each dive.',
    spawn: [0, 9, 84],
    bell: [4, 13, 59],
    jobs: [
      [
        'tone',
        'Vestry recorder',
        -63,
        13,
        15,
        'Listen to the choir',
        'A choir breathes in. Nobody breathes out.',
      ],
      ['tone', 'Crypt recorder', -21, 3, -74, 'Listen to the choir', 'A bell rings beneath your feet.'],
      [
        'tone',
        'Choir recorder',
        63,
        15,
        -22,
        'Listen to the choir',
        'The last singer knows your name. Repeat the notes at the bell.',
      ],
      ['code', 'Choir bell', 4, 13, 59, 'Play the call'],
    ],
    homes: [
      [-17, 5, 54, '1S', 'Iris'],
      [-51, 7, 27, '2S', 'Noah'],
      [-60, 5, -17, '3S', 'Oren'],
      [-43, 6, -62, '4S', 'Ada'],
      [8, 8, -67, '5S', 'Mae'],
      [54, 7, -44, '6S', 'Cleo'],
      [47, 9, 9, '7S', 'Eli'],
      [16, 5, 37, '8S', 'Alma'],
    ],
    hunters: [
      [-38, 7, 0, 33],
      [24, 10, -37, 39],
      [2, 13, 46, 24],
      [-3, 13, -41, 20, 1],
      [3, 9, -58, 21, 2],
      [-3, 6, 29, 24, 3],
    ],
    stings: 9,
  },
  {
    name: 'The Black Siphon',
    depth: 96,
    water: [0.026, 0.095, 0.135],
    mist: 0.056,
    light: 0.44,
    seed: 3481,
    current: 1.22,
    log: [
      -24,
      6,
      44,
      'The other shift',
      'There are two cities on this pump. They get our air when we sleep. They thought we were the dead ones.',
    ],
    story:
      'Beneath the city the pump is still turning, drawing air down into the dark. Shut both bypasses. Carry the seal to the turbine before it sets. Once it starts, get back to the bell.',
    hazard:
      'The seal hardens in 52 seconds. Plan the crossing before lifting it. Hunters wake as the bypasses close.',
    spawn: [0, 10, 85],
    bell: [-6, 10, 61],
    jobs: [
      [
        'valve',
        'Return bypass',
        54,
        5,
        11,
        'Isolate the bypass',
        'Sea water runs hot over your gloves.',
      ],
      [
        'valve',
        'Feed bypass',
        16,
        12,
        -61,
        'Isolate the bypass',
        'A hundred voices on the line. They all stop at once.',
      ],
      [
        'seal',
        'Seal locker',
        -65,
        6,
        -42,
        'Lift the seal',
        'Seal lifted. Reach the pump within 52 seconds.',
      ],
      [
        'pump',
        'Main turbine',
        2,
        6,
        -6,
        'Seat the seal',
        'The impeller turns. Breath pours into the city. Get out.',
      ],
      ['exit', 'Intake bell', -6, 10, 61, 'Ring the bell'],
    ],
    homes: [
      [20, 7, 55, '1P', 'Nell'],
      [62, 8, -9, '2P', 'Teo'],
      [34, 7, -42, '3P', 'June'],
      [-2, 5, -74, '4P', 'Remy'],
      [-32, 9, -57, '5P', 'Leon'],
      [-62, 5, -21, '6P', 'Paz'],
      [-30, 7, -8, '7P', 'Ruth'],
      [-18, 8, 26, '8P', 'Asa'],
    ],
    hunters: [
      [33, 7, 31, 36],
      [-7, 8, -43, 33],
      [-44, 12, -9, 34],
      [2, 10, 52, 20],
      [2, 16, -59, 22, 1],
      [-3, 16, -28, 25, 2],
      [-2, 10, 14, 27, 3],
      [2, 8, 46, 15, 4],
    ],
    stings: 12,
  },
];
export const radius = 100;
export const TANK = 90,
  AIR = 44,
  RESERVE = 16;
export const notes = ['Low', 'Mid', 'High'];
export function rng(s) {
  return () => (s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296;
}
export const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
export function sand(x, z) {
  return (
    -0.3 +
    0.42 * Math.sin(x * 0.27 + z * 0.13) +
    0.29 * Math.cos(z * 0.53 - x * 0.06) +
    0.12 * Math.sin(z * 0.27 + x * 0.96) +
    0.37 * Math.cos(z * 0.11) +
    Math.max(0, Math.max(Math.abs(x), Math.abs(z)) - 95) * 0.68
  );
}
