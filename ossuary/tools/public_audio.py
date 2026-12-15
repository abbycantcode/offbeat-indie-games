"""Regenerate the public radio clips and effects with FFmpeg and Flite."""

from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[1]
SOUND = ROOT / "web/sound"
MEDIA = ROOT / "linux/media"

# These use the game's procedural sound bank as source material.
EFFECTS = {
    "cantor": ("warden", "atempo=0.54,highpass=f=66,lowpass=f=1450,aecho=0.85:0.72:170|290:0.32|0.16"),
    "brake": ("rake", "atempo=0.85,highpass=f=100,aecho=0.8:0.8:65:0.25"),
    "howl": ("snarl", "atempo=0.6,lowpass=f=1900,aecho=0.8:0.8:170:0.3"),
    "pulse": ("warning", "atempo=0.5,lowpass=f=440,aecho=0.8:0.8:440|850:0.35|0.15"),
    "shiver": ("split", "highpass=f=220,atempo=1.15"),
    "storm": ("collapse", "atempo=0.5,lowpass=f=340,aecho=0.8:0.8:360:0.32"),
    "strike": ("crack", "highpass=f=160,aecho=0.8:0.6:80|190:0.28|0.14"),
    "undertow": ("wind", "highpass=f=48,lowpass=f=150,volume=0.65"),
}


def encode(input_args, filters, output, cwd=None):
    subprocess.run(
        ["ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error", "-y",
         *input_args, "-af", filters, "-ar", "24000", "-ac", "1", "-b:a", "80k", str(output)],
        cwd=cwd, check=True,
    )


def main():
    script = (ROOT / "web/sound.js").read_text(encoding="utf-8")
    voices = script.split("const voices={", 1)[1].split("}", 1)[0]
    lines = re.findall(r"^  (\w+):'([^\n]+)'[,]?$", voices, re.MULTILINE)
    if len(lines) != 12:
        raise RuntimeError("Expected twelve Vale radio lines in web/sound.js")

    with TemporaryDirectory() as temporary:
        stage = Path(temporary)
        outputs = {}
        for name, line in lines:
            (stage / "line.txt").write_text(
                line.replace("’", "'").replace("…", "..."), encoding="utf-8"
            )
            outputs[name] = (SOUND if name.startswith("vale") else MEDIA) / f"{name}.mp3"
            encode(
                ["-f", "lavfi", "-i", "flite=textfile=line.txt:voice=slt"],
                "atempo=0.88,highpass=f=365,lowpass=f=2900,acompressor=threshold=0.04:ratio=5:makeup=2,apad=pad_dur=0.15",
                stage / f"{name}.mp3", cwd=stage,
            )

        for name, (source, filters) in EFFECTS.items():
            outputs[name] = (SOUND if name == "cantor" else MEDIA) / f"{name}.mp3"
            encode(["-i", str(SOUND / f"{source}.mp3")], filters, stage / f"{name}.mp3")

        for name, output in outputs.items():
            output.write_bytes((stage / f"{name}.mp3").read_bytes())


if __name__ == "__main__":
    main()
