extends RefCounted
## Ayudas para pruebas de simulación: mapas abiertos y cuadros de entrada sintéticos.


static func open_map(w: int = 20, h: int = 12) -> TileMapData:
	return TileMapData.new(w, h)


static func frame_moving(dir: Vector2) -> InputFrame:
	var f := InputFrame.new()
	f.move = dir.normalized() if dir.length() > 0.0 else Vector2.ZERO
	return f


static func frame_idle() -> InputFrame:
	return InputFrame.new()


static func player_at(x: float, y: float) -> Player:
	var p := Player.new()
	p.pos = Vector2(x, y)
	return p
