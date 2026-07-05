# login_screen.gd - Local account login/register overlay
extends CanvasLayer

var mode: String = "login"  # "login" or "register"
var username: String = ""
var password: String = ""
var status_msg: String = ""
var on_logged_in: Callable

func _ready():
	_draw_screen()

func _draw_screen():
	for c in get_children():
		c.queue_free()
	await get_tree().process_frame

	var vp = get_viewport().get_visible_rect().size
	var cx = vp.x / 2.0
	var cy = vp.y / 2.0

	# Dark overlay
	var ov = ColorRect.new()
	ov.color = Color(0.04, 0.035, 0.05, 0.95)
	ov.anchors_preset = Control.PRESET_FULL_RECT
	add_child(ov)

	# Panel bg
	var pw = 400
	var ph = 320
	var px = cx - pw / 2
	var py = cy - ph / 2 - 30
	var panel = ColorRect.new()
	panel.color = Color(0.08, 0.06, 0.04)
	panel.position = Vector2(px, py)
	panel.size = Vector2(pw, ph)
	add_child(panel)

	# Gold border
	var gb = ColorRect.new()
	gb.color = Color(0.55, 0.38, 0.12)
	gb.position = Vector2(px, py)
	gb.size = Vector2(pw, 2)
	add_child(gb)

	# Title
	var title = Label.new()
	title.text = "◆  A C C O U N T  ◆"
	title.position = Vector2(px, py + 12)
	title.size = Vector2(pw, 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.55, 0.38, 0.12))
	title.add_theme_font_size_override("font_size", 18)
	add_child(title)

	# Mode text
	var mt = Label.new()
	mt.text = "LOGIN" if mode == "login" else "REGISTER"
	mt.position = Vector2(px, py + 46)
	mt.size = Vector2(pw, 22)
	mt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mt.add_theme_color_override("font_color", Color(0.8, 0.7, 0.5))
	mt.add_theme_font_size_override("font_size", 14)
	add_child(mt)

	# Username
	var ul = Label.new()
	ul.text = "Username:"
	ul.position = Vector2(px + 30, py + 85)
	ul.size = Vector2(pw - 60, 18)
	ul.add_theme_color_override("font_color", Color(0.6, 0.55, 0.4))
	ul.add_theme_font_size_override("font_size", 12)
	add_child(ul)

	var ubg = ColorRect.new()
	ubg.color = Color(0.12, 0.1, 0.08)
	ubg.position = Vector2(px + 30, py + 105)
	ubg.size = Vector2(pw - 60, 30)
	add_child(ubg)

	var uf = LineEdit.new()
	uf.name = "UsernameField"
	uf.placeholder_text = "Enter username"
	uf.position = Vector2(px + 34, py + 107)
	uf.size = Vector2(pw - 68, 26)
	uf.add_theme_color_override("font_color", Color(0.9, 0.85, 0.75))
	uf.add_theme_color_override("placeholder_color", Color(0.3, 0.25, 0.2))
	uf.add_theme_font_size_override("font_size", 14)
	add_child(uf)

	# Password
	var pl = Label.new()
	pl.text = "Password:"
	pl.position = Vector2(px + 30, py + 145)
	pl.size = Vector2(pw - 60, 18)
	pl.add_theme_color_override("font_color", Color(0.6, 0.55, 0.4))
	pl.add_theme_font_size_override("font_size", 12)
	add_child(pl)

	var pbg = ColorRect.new()
	pbg.color = Color(0.12, 0.1, 0.08)
	pbg.position = Vector2(px + 30, py + 165)
	pbg.size = Vector2(pw - 60, 30)
	add_child(pbg)

	var pf = LineEdit.new()
	pf.name = "PasswordField"
	pf.placeholder_text = "Enter password"
	pf.secret = true
	pf.position = Vector2(px + 34, py + 167)
	pf.size = Vector2(pw - 68, 26)
	pf.add_theme_color_override("font_color", Color(0.9, 0.85, 0.75))
	pf.add_theme_color_override("placeholder_color", Color(0.3, 0.25, 0.2))
	pf.add_theme_font_size_override("font_size", 14)
	add_child(pf)

	# Submit button
	var btn_x = cx - 100
	var btn_y = py + 220
	var btn_bg = ColorRect.new()
	btn_bg.name = "SubmitBtn"
	btn_bg.color = Color(0.15, 0.1, 0.05)
	btn_bg.position = Vector2(btn_x, btn_y)
	btn_bg.size = Vector2(200, 36)
	add_child(btn_bg)

	var btn_gb = ColorRect.new()
	btn_gb.color = Color(0.55, 0.38, 0.12)
	btn_gb.position = Vector2(btn_x, btn_y)
	btn_gb.size = Vector2(200, 2)
	add_child(btn_gb)

	var btn_lbl = Label.new()
	btn_lbl.name = "SubmitLabel"
	btn_lbl.text = "▶  LOGIN" if mode == "login" else "▶  REGISTER"
	btn_lbl.position = Vector2(btn_x, btn_y)
	btn_lbl.size = Vector2(200, 36)
	btn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	btn_lbl.add_theme_color_override("font_color", Color(0.8, 0.65, 0.2))
	btn_lbl.add_theme_font_size_override("font_size", 14)
	add_child(btn_lbl)

	submit_rect = Rect2(btn_x, btn_y, 200, 36)

	# Toggle mode
	var tm_x = cx - 100
	var tm_y = btn_y + 50
	var tm_bg = ColorRect.new()
	tm_bg.name = "ToggleMode"
	tm_bg.color = Color(0.1, 0.07, 0.04)
	tm_bg.position = Vector2(tm_x, tm_y)
	tm_bg.size = Vector2(200, 28)
	add_child(tm_bg)

	var tm_lbl = Label.new()
	tm_lbl.name = "ToggleLabel"
	tm_lbl.text = "No account? Register →" if mode == "login" else "Have an account? Login →"
	tm_lbl.position = Vector2(tm_x, tm_y)
	tm_lbl.size = Vector2(200, 28)
	tm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tm_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tm_lbl.add_theme_color_override("font_color", Color(0.45, 0.4, 0.3))
	tm_lbl.add_theme_font_size_override("font_size", 11)
	add_child(tm_lbl)

	toggle_rect = Rect2(tm_x, tm_y, 200, 28)

	# Status message
	status_label = Label.new()
	status_label.name = "StatusLabel"
	status_label.position = Vector2(px + 30, py + ph - 30)
	status_label.size = Vector2(pw - 60, 22)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", Color(0.8, 0.3, 0.2))
	status_label.add_theme_font_size_override("font_size", 11)
	add_child(status_label)

var submit_rect: Rect2
var toggle_rect: Rect2
var status_label: Label

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER:
			_do_submit()
		if event.keycode == KEY_TAB:
			# Switch focus between fields
			var uf = get_node_or_null("UsernameField")
			var pf = get_node_or_null("PasswordField")
			if uf and pf:
				if uf.has_focus():
					pf.grab_focus()
				else:
					uf.grab_focus()

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos = event.position
		if submit_rect.has_point(pos):
			_do_submit()
		elif toggle_rect.has_point(pos):
			mode = "register" if mode == "login" else "login"
			_draw_screen()

func _do_submit():
	var uf = get_node_or_null("UsernameField")
	var pf = get_node_or_null("PasswordField")
	if not uf or not pf:
		return
	var user = uf.text.strip_edges()
	var passwd = pf.text.strip_edges()
	if user == "" or passwd == "":
		_set_status("Username and password required", Color(0.8, 0.3, 0.2))
		return
	if passwd.length() < 3:
		_set_status("Password must be at least 3 characters", Color(0.8, 0.3, 0.2))
		return

	if mode == "login":
		_try_login(user, passwd)
	else:
		_try_register(user, passwd)

func _try_login(user: String, passwd: String):
	var path = "user://saves/" + user + ".save"
	if not FileAccess.file_exists(path):
		_set_status("Account not found", Color(0.8, 0.3, 0.2))
		return
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		_set_status("Could not open save file", Color(0.8, 0.3, 0.2))
		return
	var data = file.get_var()
	var stored_pass = data.get("password", "")
	if passwd != stored_pass:
		_set_status("Wrong password", Color(0.8, 0.3, 0.2))
		return
	_set_status("Login successful!", Color(0.3, 0.8, 0.3))
	await get_tree().create_timer(0.3).timeout
	_load_account(user, data)

func _try_register(user: String, passwd: String):
	var path = "user://saves/" + user + ".save"
	if FileAccess.file_exists(path):
		_set_status("Account already exists", Color(0.8, 0.3, 0.2))
		return
	var data = {
		"password": passwd,
		"gold": 0,
		"shards": {"Common": 0, "Uncommon": 0, "Rare": 0, "Epic": 0, "Legendary": 0},
		"level": 1,
		"xp": 0,
		"current_wave": 0,
		"equipment": {},
		"inventory": [],
	}
	var dir = DirAccess.open("user://")
	if dir:
		dir.make_dir("saves")
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_var(data)
		_set_status("Account created! Logging in...", Color(0.3, 0.8, 0.3))
		await get_tree().create_timer(0.3).timeout
		_load_account(user, data)
	else:
		_set_status("Could not save account", Color(0.8, 0.3, 0.2))

func _load_account(user: String, data: Dictionary):
	if on_logged_in.is_valid():
		on_logged_in.call(user, data)
	queue_free()

func _set_status(msg: String, color: Color):
	if status_label:
		status_label.text = msg
		status_label.add_theme_color_override("font_color", color)
