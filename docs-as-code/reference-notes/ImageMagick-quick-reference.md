# ImageMagick Quick Reference

ImageMagick is a command-line toolkit for creating, inspecting, converting, and manipulating images. It is particularly useful for batch processing and automation.

## Installation

```bash
sudo dnf install ImageMagick
```

## Core Utilities

| Utility | Purpose |
|---|---|
| `magick` | General image processing (ImageMagick 7) |
| `convert` | General image processing (ImageMagick 6) |
| `identify` | Inspect image properties |
| `mogrify` | Batch process images |
| `compare` | Compare image differences |
| `montage` | Arrange images into a grid |
| `composite` | Overlay images |
| `display` | Display images graphically |
| `import` | Capture screenshots (X11) |

Examples use ImageMagick 7 syntax. For ImageMagick 6, replace `magick` with `convert` or invoke the appropriate utility directly.

## Basic Syntax

```bash
magick INPUT [OPTIONS] OUTPUT
```

Operations are generally applied sequentially, from left to right.

## Common Commands

### Conversion

```bash
magick input.png output.jpg
magick input.svg output.png
magick input.jpg output.webp
```

### Inspection

```bash
magick identify input.png
magick identify -verbose input.png
magick identify -format '%wx%h\n' input.png
```

Common format specifiers:

| Specifier | Description |
|---|---|
| `%w` | Width |
| `%h` | Height |
| `%m` | Image format |
| `%b` | File size |
| `%f` | Filename |
| `%z` | Image depth |
| `%k` | Number of unique colors |

### Resizing and Cropping

```bash
magick input.png -resize 1920x1080 output.png
magick input.png -resize 50% output.png
magick input.png -crop 800x600+100+200 +repage output.png
```

Geometry syntax:

| Geometry | Behavior |
|---|---|
| `1920x1080` | Fit within dimensions |
| `1920x1080!` | Force exact dimensions |
| `1920x1080^` | Scale to fill dimensions |
| `1920x1080>` | Shrink only |
| `1920x1080<` | Enlarge only |
| `1920x` | Set width |
| `x1080` | Set height |
| `50%` | Scale proportionally |
| `800x600+100+200` | Width, height, X and Y offsets |

Quote geometry arguments containing shell special characters.

### Rotation and Orientation

```bash
# Rotate clockwise
magick input.png -rotate 90 output.png

# Mirror vertically
magick input.png -flip output.png

# Mirror horizontally
magick input.png -flop output.png

# Correct orientation using metadata
magick input.jpg -auto-orient output.jpg
```

### Color and Appearance

```bash
# Darken
magick input.png -brightness-contrast -20x0 output.png

# Grayscale
magick input.png -colorspace Gray output.png

# Blur
magick input.png -blur 0x5 output.png

# Sharpen
magick input.png -sharpen 0x2 output.png

# Invert colors
magick input.png -negate output.png
```

### Compression and Metadata

```bash
# Reduce JPEG quality
magick input.jpg -quality 80 output.jpg

# Reduce color palette
magick input.png -colors 256 output.png

# Remove metadata and embedded profiles
magick input.jpg -auto-orient -strip output.jpg
```

### Combining Images

```bash
# Vertical stacking
magick a.png b.png -append output.png

# Horizontal stacking
magick a.png b.png +append output.png

# Overlay an image
magick background.png logo.png \
    -gravity southeast \
    -geometry +20+20 \
    -composite output.png

# Generate a thumbnail grid
magick montage *.jpg \
    -thumbnail 200x200 \
    -tile 4x \
    -geometry +5+5 \
    grid.jpg
```

### Generating Images

```bash
# Solid background
magick -size 1920x1080 xc:black output.png

# Transparent canvas
magick -size 1920x1080 xc:none output.png

# Gradient
magick -size 1920x1080 \
    gradient:black-gray output.png

# Animated GIF
magick -delay 20 -loop 0 frame*.png output.gif
```

### Adding Text

```bash
magick input.png \
    -gravity center \
    -fill white \
    -pointsize 48 \
    -annotate +0+0 "Hello World" \
    output.png
```

### Comparing Images

```bash
magick compare -metric AE a.png b.png diff.png
```

The Absolute Error (AE) metric reports the number of differing pixels.

## Common Workflows

### Batch Conversion

```bash
magick mogrify -format webp *.png
```

### Batch Optimization

```bash
mkdir -p processed

magick mogrify \
    -path processed \
    -resize '1920x1080>' \
    -quality 85 \
    -strip \
    *.jpg
```

**Warning:** `mogrify` can overwrite original images. Use `-path` to preserve them.

### Prepare a Desktop or GRUB Background

```bash
magick input.png \
    -resize '1920x1080^' \
    -gravity center \
    -extent 1920x1080 \
    -brightness-contrast -20x0 \
    -strip \
    background.png
```

### Extract Image Properties in Bash

```bash
dimensions=$(magick identify -format '%wx%h' input.png)
echo "$dimensions"
```

### Process Images Through a Pipeline

```bash
magick input.png -resize 50% png:- |
    magick - -colorspace Gray output.png
```

The `-` represents standard input or standard output, depending on its position.

## Advanced Operations

| Option | Purpose |
|---|---|
| `-edge` | Edge detection |
| `-threshold` | Binary image segmentation |
| `-fft` | Fast Fourier transform |
| `-convolve` | Kernel-based filtering |
| `-equalize` | Histogram equalization |
| `-fx` | Pixel-level mathematical expressions |
| `-evaluate` | Pixel arithmetic |
| `-morphology` | Shape and structure processing |
| `+noise` | Artificial noise generation |

```bash
# Edge detection
magick input.png -colorspace Gray -edge 2 output.png

# Binary segmentation
magick input.png -colorspace Gray -threshold 50% output.png

# Pixel-level arithmetic
magick input.png -fx '1-u' output.png
```

## Practical Use Cases

- Batch image conversion and compression.
- Generating desktop and bootloader backgrounds.
- Preparing screenshots for documentation.
- Generating thumbnails and graphical assets.
- Removing sensitive image metadata.
- Automated graphical regression testing.
- Creating watermarks and overlays.
- Performing basic computer vision and image analysis.
- Automating image processing with Bash, Ansible, and CI/CD pipelines.

## Help and Discovery

```bash
magick -version
magick -help
magick -list format
magick -list font
magick -list color
magick -list filter
magick -list compose
magick -list gravity
magick -list policy
```

## References

- [Official Documentation](https://imagemagick.org/)
- [Command-Line Options](https://imagemagick.org/command-line-options/)
- [Usage Examples](https://usage.imagemagick.org/)
- [Security Policy](https://imagemagick.org/security-policy/)
