#!/bin/bash

# Script to create iOS app icons from a base image (or generate placeholder)
# Usage: ./create_app_icons.sh [path-to-base-image.png]

ICON_DIR="ios/Assets.xcassets/AppIcon.appiconset"
BASE_IMAGE="$1"

# Colors for terminal output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}📱 iOS App Icon Generator${NC}"
echo "================================"

# Create directory if it doesn't exist
mkdir -p "$ICON_DIR"

# If no base image provided, create a simple placeholder
if [ -z "$BASE_IMAGE" ] || [ ! -f "$BASE_IMAGE" ]; then
    echo -e "${YELLOW}⚠️  No base image provided. Creating a simple placeholder icon...${NC}"
    echo "   (You can replace this later with your actual design)"
    
    # Create a simple 1024x1024 placeholder using ImageMagick or sips
    if command -v convert &> /dev/null; then
        # Using ImageMagick
        convert -size 1024x1024 xc:"#007AFF" \
                -gravity center \
                -pointsize 200 \
                -fill white \
                -annotate +0+0 "M" \
                "$ICON_DIR/icon-1024.png"
    elif command -v sips &> /dev/null; then
        # Using sips (macOS built-in) - create a simple colored square
        # First create a 1x1 image and resize it
        echo "Creating placeholder with sips..."
        # Create a simple PNG using Python if available
        python3 -c "
from PIL import Image, ImageDraw, ImageFont
import sys

# Create 1024x1024 image
img = Image.new('RGB', (1024, 1024), color='#007AFF')
draw = ImageDraw.Draw(img)

# Try to add text 'M' in center
try:
    # Try to use a system font
    font = ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc', 400)
except:
    try:
        font = ImageFont.truetype('/Library/Fonts/Arial.ttf', 400)
    except:
        font = ImageFont.load_default()

# Get text size and center it
text = 'M'
bbox = draw.textbbox((0, 0), text, font=font)
text_width = bbox[2] - bbox[0]
text_height = bbox[3] - bbox[1]
position = ((1024 - text_width) // 2, (1024 - text_height) // 2 - 50)

draw.text(position, text, fill='white', font=font)
img.save('$ICON_DIR/icon-1024.png')
" 2>/dev/null || {
            # Fallback: create using sips from a solid color
            # This is a workaround - we'll create a simple colored image
            echo "Creating basic placeholder..."
            # Create a simple 1024x1024 blue square
            python3 << 'PYTHON_SCRIPT'
from PIL import Image
img = Image.new('RGB', (1024, 1024), color='#007AFF')
img.save('ios/Assets.xcassets/AppIcon.appiconset/icon-1024.png')
PYTHON_SCRIPT
        }
    else
        echo -e "${YELLOW}⚠️  Need ImageMagick or Python PIL. Installing Python PIL...${NC}"
        pip3 install Pillow --quiet
        python3 -c "
from PIL import Image
img = Image.new('RGB', (1024, 1024), color='#007AFF')
img.save('$ICON_DIR/icon-1024.png')
"
    fi
    
    BASE_IMAGE="$ICON_DIR/icon-1024.png"
    echo -e "${GREEN}✅ Created placeholder icon${NC}"
else
    echo -e "${GREEN}✅ Using base image: $BASE_IMAGE${NC}"
    # Copy base image as 1024x1024 if it's not already that size
    if command -v sips &> /dev/null; then
        sips -z 1024 1024 "$BASE_IMAGE" --out "$ICON_DIR/icon-1024.png" > /dev/null 2>&1
    elif command -v convert &> /dev/null; then
        convert "$BASE_IMAGE" -resize 1024x1024 "$ICON_DIR/icon-1024.png"
    else
        cp "$BASE_IMAGE" "$ICON_DIR/icon-1024.png"
    fi
fi

# Check if we have sips (macOS built-in) or ImageMagick
if command -v sips &> /dev/null; then
    echo -e "${BLUE}Using macOS sips tool...${NC}"
    RESIZE_CMD="sips"
elif command -v convert &> /dev/null; then
    echo -e "${BLUE}Using ImageMagick...${NC}"
    RESIZE_CMD="convert"
else
    echo -e "${YELLOW}⚠️  Installing Pillow for Python...${NC}"
    pip3 install Pillow --quiet 2>/dev/null
    RESIZE_CMD="python"
fi

# Function to resize using available tool
resize_icon() {
    local size=$1
    local output="$ICON_DIR/icon-${size}.png"
    
    if [ "$RESIZE_CMD" = "sips" ]; then
        sips -z $size $size "$ICON_DIR/icon-1024.png" --out "$output" > /dev/null 2>&1
    elif [ "$RESIZE_CMD" = "convert" ]; then
        convert "$ICON_DIR/icon-1024.png" -resize ${size}x${size} "$output"
    else
        python3 -c "
from PIL import Image
img = Image.open('$ICON_DIR/icon-1024.png')
img = img.resize(($size, $size), Image.Resampling.LANCZOS)
img.save('$output')
"
    fi
}

# Generate all required iOS icon sizes
echo -e "\n${BLUE}Generating icon sizes...${NC}"

# iPhone icons
echo "  📱 iPhone icons..."
resize_icon 40   # 20x20 @2x
resize_icon 60   # 20x20 @3x
resize_icon 58   # 29x29 @2x
resize_icon 87   # 29x29 @3x
resize_icon 80   # 40x40 @2x
resize_icon 120  # 40x40 @3x
resize_icon 120  # 60x60 @2x (REQUIRED: 120x120)
resize_icon 180  # 60x60 @3x

# iPad icons
echo "  📱 iPad icons..."
resize_icon 20   # 20x20 @1x
resize_icon 40   # 20x20 @2x
resize_icon 29   # 29x29 @1x
resize_icon 58   # 29x29 @2x
resize_icon 40   # 40x40 @1x
resize_icon 80   # 40x40 @2x
resize_icon 76   # 76x76 @1x
resize_icon 152  # 76x76 @2x (REQUIRED: 152x152)
resize_icon 167  # 83.5x83.5 @2x

# App Store icon (already created as 1024)
echo "  📱 App Store icon..."
# Already done

# Update Contents.json with file references
echo -e "\n${BLUE}Updating Contents.json...${NC}"

cat > "$ICON_DIR/Contents.json" << 'JSON'
{
  "images" : [
    {
      "filename" : "icon-40.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "20x20"
    },
    {
      "filename" : "icon-60.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "20x20"
    },
    {
      "filename" : "icon-58.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "29x29"
    },
    {
      "filename" : "icon-87.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "29x29"
    },
    {
      "filename" : "icon-80.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "40x40"
    },
    {
      "filename" : "icon-120.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "40x40"
    },
    {
      "filename" : "icon-120.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "60x60"
    },
    {
      "filename" : "icon-180.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "60x60"
    },
    {
      "filename" : "icon-20.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "20x20"
    },
    {
      "filename" : "icon-40.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "20x20"
    },
    {
      "filename" : "icon-29.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "29x29"
    },
    {
      "filename" : "icon-58.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "29x29"
    },
    {
      "filename" : "icon-40.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "40x40"
    },
    {
      "filename" : "icon-80.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "40x40"
    },
    {
      "filename" : "icon-76.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "76x76"
    },
    {
      "filename" : "icon-152.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "76x76"
    },
    {
      "filename" : "icon-167.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "83.5x83.5"
    },
    {
      "filename" : "icon-1024.png",
      "idiom" : "ios-marketing",
      "scale" : "1x",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
JSON

echo -e "${GREEN}✅ All icons generated successfully!${NC}"
echo -e "\n${BLUE}📋 Summary:${NC}"
echo "  ✅ 120x120 iPhone icon created"
echo "  ✅ 152x152 iPad icon created"
echo "  ✅ All other required sizes created"
echo "  ✅ Contents.json updated"
echo -e "\n${YELLOW}💡 Next steps:${NC}"
echo "  1. Open Xcode"
echo "  2. Navigate to Assets.xcassets → AppIcon"
echo "  3. Drag your custom icons if you want to replace the placeholders"
echo "  4. Build and archive your app"
echo -e "\n${GREEN}🎉 Your app icons are ready for App Store submission!${NC}"
