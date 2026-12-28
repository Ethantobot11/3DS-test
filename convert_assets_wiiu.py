#!/usr/bin/env python3
"""
convert_assets_wiiu.py - Generate .cea animation files from PNG+XML atlases
for the Wii U port of 3DS-test (Deltarune).

This reads .xml atlas files (Tiled/TexturePacker format) alongside .png
textures and generates .cea files that G2Animate can load directly on Wii U.
No CEA/T3X conversion needed - PNG+XML are used as-is.

Usage:
    python3 convert_assets_wiiu.py
"""

import os
import sys
import xml.etree.ElementTree as ET
import re

ASSETS_DIR = "assets"
CEA_DIR = "assets/romfs/assets/images"  # Output CEA files here

def parse_atlas_xml(xml_path):
    """Parse a TexturePacker-style XML atlas and return frame data."""
    frames = {}
    try:
        tree = ET.parse(xml_path)
        root = tree.getroot()
        for subtex in root.findall(".//SubTexture"):
            name = subtex.get("name", "")
            x = float(subtex.get("x", "0"))
            y = float(subtex.get("y", "0"))
            w = float(subtex.get("width", "0"))
            h = float(subtex.get("height", "0"))
            frameX = float(subtex.get("frameX", "0"))
            frameY = float(subtex.get("frameY", "0"))
            frameWidth = float(subtex.get("frameWidth", str(w)))
            frameHeight = float(subtex.get("frameHeight", str(h)))
            frames[name] = {
                'x': x, 'y': y, 'w': w, 'h': h,
                'frameX': frameX, 'frameY': frameY,
                'frameWidth': frameWidth, 'frameHeight': frameHeight,
            }
    except Exception as e:
        print(f"  WARNING: Failed to parse XML {xml_path}: {e}")
    return frames

def generate_cea(xml_path, png_path, output_dir):
    """Generate a .cea file from a PNG+XML atlas pair."""
    name = os.path.splitext(os.path.basename(xml_path))[0]
    t3x_name = os.path.basename(png_path)

    frames = parse_atlas_xml(xml_path)
    if not frames:
        print(f"  WARNING: No frames found in {xml_path}, skipping CEA generation.")
        return False

    # Build CEA lines
    # Format: atlasFile?srcX?srcY?srcWidth?srcHeight?offsetX?offsetY?frameWidth?frameHeight?animName-frameIdx
    anim_counters = {}
    cea_lines = []

    for frame_name, f in frames.items():
        # Determine animation name from frame name
        match = re.search(r'^(.*?)(\d+)$', frame_name)
        if match:
            anim_name = match.group(1)
            if anim_name.endswith('_'):
                anim_name = anim_name[:-1]
            if anim_name not in anim_counters:
                anim_counters[anim_name] = 0
            frame_idx = anim_counters[anim_name]
            anim_counters[anim_name] += 1
            full_key = f"{anim_name}-{frame_idx}"
        else:
            full_key = f"{frame_name}-0"

        line = (f"{t3x_name}?{int(f['x'])}?{int(f['y'])}?"
                f"{int(f['w'])}?{int(f['h'])}?{int(f['frameX'])}?{int(f['frameY'])}?"
                f"{int(f['frameWidth'])}?{int(f['frameHeight'])}?{full_key}")
        cea_lines.append(line)

    cea_path = os.path.join(output_dir, name + ".cea")
    os.makedirs(output_dir, exist_ok=True)
    with open(cea_path, "w", encoding="utf-8") as f:
        f.write("\n".join(cea_lines) + "\n")
    print(f"  Generated {cea_path} ({len(cea_lines)} frames)")
    return True

def main():
    if not os.path.exists(ASSETS_DIR):
        print(f"No '{ASSETS_DIR}' directory found. Skipping conversion.")
        return

    png_files = []
    xml_files = {}

    for root, dirs, files in os.walk(ASSETS_DIR):
        for file in files:
            file_path = os.path.join(root, file)
            name, ext = os.path.splitext(file)
            ext = ext.lower()

            if ext == ".xml":
                xml_files[name] = file_path
            elif ext == ".png":
                png_files.append((root, name, file_path))

    processed = 0
    for root, name, png_path in png_files:
        xml_path = xml_files.get(name)
        if xml_path:
            print(f"Processing atlas: {name} (in {root})")
            if generate_cea(xml_path, png_path, os.path.join(root, "..", "romfs", "assets", "images")):
                processed += 1
        else:
            print(f"  Skipping {name}.png (no matching .xml atlas)")

    print(f"\nConversion complete: {processed} CEA files generated.")

if __name__ == "__main__":
    main()
