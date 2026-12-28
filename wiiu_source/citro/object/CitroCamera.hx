package citro.object;

import citro.CitroG;
import citro.backend.CitroColor;

class CitroCamera extends CitroObject {
	public var zoom:Float = 1;

	public function new(x:Float = 0, y:Float = 0) {
		super();
		this.x = x;
		this.y = y;
	}

	override function update():Bool {
		if (isDestroyed || !visible || alpha <= 0 || scale == null) return false;
		super.update();
		return true;
	}

	public function follow(target:CitroObject, lerp:Float = 0.1):Void {
		if (target == null) return;
		x += (target.x - x) * lerp;
		y += (target.y - y) * lerp;
		CitroG.cameraX = x;
		CitroG.cameraY = y;
		CitroG.cameraZoom = zoom;
	}
}
