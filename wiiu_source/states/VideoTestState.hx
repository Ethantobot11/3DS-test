package states;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;

/**
 * Stub video test state for Wii U (3DS MVD video playback not supported).
 */
class VideoTestState extends CitroState {
	public function new() {
		super();
	}

	override public function create():Void {
		var msg = new CitroText(0, 0, "Video playback not available on Wii U.");
		msg.scale.set(0.5, 0.5);
		msg.screenCenter();
		msg.bottom = false;
		CitroG.state.members.push(msg);
	}

	override public function update(delta:Int):Void {
		super.update(delta);
	}
}
