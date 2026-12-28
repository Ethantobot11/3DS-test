package citro.object;

import cpp.Pointer;
import sdl.SDL;
import sdl.SDL_Texture;
import sdl.SDLUtil;
import g2x.G2;
import citro.CitroG;
import citro.backend.CitroColor;
import g2x.G2Atlas;

/**
 * Wii U sprite backed by SDL2 textures (PNG/JPG) through G2X-WiiU.
 * Supports PNG+XML atlases flixel-style via loadGraphicFromAtlas().
 */
class CitroSprite extends CitroObject {
	public var srcX:Float = 0;
	public var srcY:Float = 0;
	public var srcWidth:Float = 0;
	public var srcHeight:Float = 0;
	public var useSrcRect:Bool = false;
	public var frame(default, set):Int = 0;
	public var totalFrames(default, null):Int = 0;
	public var sheetWidth:Float = 0;
	public var sheetHeight:Float = 0;
	public var flipX:Bool = false;
	public var flipY:Bool = false;

	var graphicPath:String = null;
	var frameWidth:Float = 0;
	var frameHeight:Float = 0;

	/** The atlas this sprite uses (null if not an atlas sprite). */
	public var atlas(default, null):G2Atlas = null;
	/** Current frame data from the atlas. */
	public var atlasFrame(default, null):{ x:Float, y:Float, w:Float, h:Float } = null;

	public function new(x:Float = 0, y:Float = 0) {
		super();
		this.x = x;
		this.y = y;
	}

	inline public function makeGraphic(Width:Float, Height:Float, Col:CitroColor = 0xFFFFFFFF):CitroSprite {
		width = Width;
		height = Height;
		color = Col;
		graphicPath = null;
		atlas = null;
		atlasFrame = null;
		return this;
	}

	public function setSourceRect(x:Float, y:Float, w:Float, h:Float):Bool {
		srcX = x;
		srcY = y;
		srcWidth = w;
		srcHeight = h;
		useSrcRect = true;
		width = w;
		height = h;
		return true;
	}

	/**
	 * Loads a PNG+XML atlas flixel-style. No CEA/T3X conversion needed.
	 *
	 * @param xmlPath Path to the .xml atlas file
	 * @param texturePath Path to the .png texture file
	 * @param firstFrameName Optional specific frame name to use as the initial frame
	 * @return true on success
	 */
	public function loadGraphicFromAtlas(xmlPath:String, texturePath:String, ?firstFrameName:String):Bool {
		graphicPath = texturePath;
		final tex = G2.caches.getTexture(texturePath);
		if (tex == null) {
			trace("ERROR: Failed to load atlas texture: " + texturePath);
			return false;
		}
		texture = tex;

		atlas = new G2Atlas(xmlPath, xmlPath, texturePath);
		if (atlas.frames.length == 0) {
			trace("ERROR: Atlas has no frames: " + xmlPath);
			return false;
		}

		SDLUtil.queryTexture(texture);
		sheetWidth = SDLUtil.textureWidth();
		sheetHeight = SDLUtil.textureHeight();

		// Pick the first frame (or the named one)
		var frameName:String = firstFrameName;
		if (frameName == null || !atlas.frames.exists(frameName)) {
			frameName = atlas.frames.keys()[0];
		}

		return setFrameFromAtlas(frameName);
	}

	public function loadGraphic(file:String, ?frameWidthIn:Float = 0, ?frameHeightIn:Float = 0):Bool {
		final path = G2.resolveAsset(file);
		final tex = G2.caches.getTexture(path, false);
		if (tex == null) {
			trace("ERROR: Sprite load failed: " + file);
			return false;
		}
		graphicPath = path;
		SDLUtil.queryTexture(tex);
		sheetWidth = SDLUtil.textureWidth();
		sheetHeight = SDLUtil.textureHeight();
		useSrcRect = false;
		srcX = 0; srcY = 0; srcWidth = 0; srcHeight = 0;
		frameWidth = frameWidthIn;
		frameHeight = frameHeightIn;

		if (frameWidthIn > 0 && frameHeightIn > 0) {
			width = frameWidthIn;
			height = frameHeightIn;
			final framesPerRow = Std.int(sheetWidth / frameWidthIn);
			final framesPerCol = Std.int(sheetHeight / frameHeightIn);
			totalFrames = framesPerRow * framesPerCol;
			G2.caches.setMeta(path + "_frames", totalFrames);
		} else {
			width = sheetWidth;
			height = sheetHeight;
			totalFrames = 1;
		}
		frame = 0;
		return true;
	}

	/**
	 * Sets the source rect to a named frame from the current atlas.
	 * @return true if the frame was found and applied
	 */
	public function setFrameFromAtlas(frameName:String):Bool {
		if (atlas == null) return false;
		final f = atlas.getFrame(frameName);
		if (f == null) return false;

		atlasFrame = f;
		srcX = f.x;
		srcY = f.y;
		srcWidth = f.w;
		srcHeight = f.h;
		width = f.w;
		height = f.h;
		useSrcRect = true;
		frame = 0;
		totalFrames = atlas.frames.length;
		return true;
	}

	public function setFrame(frameIndex:Int):Void {
		if (frameIndex < 0 || frameIndex >= totalFrames) return;
		frame = frameIndex;
	}

	function set_frame(value:Int):Int {
		return value;
	}

	public function loadGraphicFromSprite(Sprite:CitroSprite):Bool {
		if (Sprite == null) return false;
		graphicPath = Sprite.graphicPath;
		width = Sprite.width;
		height = Sprite.height;
		sheetWidth = Sprite.sheetWidth;
		sheetHeight = Sprite.sheetHeight;
		frameWidth = Sprite.frameWidth;
		frameHeight = Sprite.frameHeight;
		frame = Sprite.frame;
		totalFrames = Sprite.totalFrames;
		srcX = Sprite.srcX;
		srcY = Sprite.srcY;
		srcWidth = Sprite.srcWidth;
		srcHeight = Sprite.srcHeight;
		useSrcRect = Sprite.useSrcRect;
		flipX = Sprite.flipX;
		flipY = Sprite.flipY;
		atlas = Sprite.atlas;
		atlasFrame = Sprite.atlasFrame;
		return true;
	}

	public function drawRaw(drawX:Float, drawY:Float):Void {
		if (isDestroyed || !visible || alpha <= 0 || scale == null) return;
		final sx = Math.abs(scale.x);
		final sy = Math.abs(scale.y);
		final dw = width * sx;
		final dh = height * sy;
		final col = cast color;
		final a = Std.int(Math.max(0, Math.min(1, alpha * (((col >> 24) & 0xFF) / 255.0))) * 255);

		final tex:Pointer<SDL_Texture> = graphicPath != null ? G2.caches.getTexture(graphicPath, G2.onBottom()) : null;
		if (tex == null) {
			G2.drawRect(drawX, drawY, dw, dh, cast color, alpha, angle);
			return;
		}

		SDL.setTextureColorMod(tex, (col >> 16) & 0xFF, (col >> 8) & 0xFF, col & 0xFF);
		SDL.setTextureAlphaMod(tex, a);

		var rx:Float = 0;
		var ry:Float = 0;
		var rw:Float = sheetWidth;
		var rh:Float = sheetHeight;
		if (useSrcRect) {
			rx = srcX; ry = srcY; rw = srcWidth; rh = srcHeight;
		} else if (frameWidth > 0 && frameHeight > 0 && totalFrames > 1) {
			final cols = Std.int(sheetWidth / frameWidth);
			final f = frame < 0 ? 0 : (frame >= totalFrames ? totalFrames - 1 : frame);
			rx = (f % cols) * frameWidth;
			ry = Std.int(f / cols) * frameHeight;
			rw = frameWidth;
			rh = frameHeight;
		}
		final flip = (flipX ? 1 : 0) | (flipY ? 2 : 0);
		G2.drawTexturePart(tex, Std.int(rx), Std.int(ry), Std.int(rw), Std.int(rh),
			drawX, drawY, dw, dh, angle, flip);
	}

	override function update():Bool {
		if (isDestroyed || !visible || alpha <= 0) return false;
		if (scale == null) return false;
		super.update();
		drawRaw(x, y);
		return true;
	}

	override function destroy() {
		graphicPath = null;
		atlas = null;
		atlasFrame = null;
		super.destroy();
	}
}
