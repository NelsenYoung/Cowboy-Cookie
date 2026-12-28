class_name PlaceholderAdProvider
extends AdProvider
## Debug builds only: a full-screen stand-in with a countdown before it can be closed.

func show_ad(host: Node) -> void:
	var screen := UIKit.page()
	screen.visible = true
	screen.add_theme_stylebox_override("panel", WoodStyle.wall())
	host.add_child(screen)
	var column := UIKit.board_column(screen, 40)
	column.add_child(UIKit.heading("Your ad here", 56))
	column.add_child(UIKit.label("(placeholder - debug builds only)", 32))
	var close := UIKit.button("")
	close.disabled = true
	column.add_child(close)
	for remaining in range(GameConfig.AD_SECONDS, 0, -1):
		close.text = "Close in %d" % remaining
		await host.get_tree().create_timer(1.0).timeout
	close.text = "Close"
	close.disabled = false
	await close.pressed
	screen.queue_free()
