extends SceneTree

const Game = preload("res://game.gd")

func _initialize():
	for locale in ["ca","es","en"]:
		TranslationServer.set_locale(locale)
		var csv := FileAccess.open("res://i18n/messages.csv",FileAccess.READ)
		var column := csv.get_csv_line().find(locale)
		while not csv.eof_reached():
			var row := csv.get_csv_line()
			if row.size()>1:
				assert(tr(row[0]) == row[column])
		for level in 3:
			var game := Game.new()
			game.results.directory = OS.get_environment("STROOP_TEST_DIR")
			assert(not game.results.directory.is_empty())
			game.start(level,locale,0)
			var now := 0
			for i in Game.SIZE:
				var t: Dictionary = game.trials[i]
				assert(t.rule == ("word" if level == 2 and i%2 else "ink"))
				assert(maxi(t.ink,t.word) < (6 if level == 2 else 4))
				game.onset = now
				now += 400000 if t.ink == t.word else 550000
				var ok := game.answer(t[t.rule] if i else -1, now)
				assert(ok == (i != 0))
				if i == 2: assert(game.metrics(now).stroop_cost_ms == null)
			var data := game.metrics(now)
			assert(data.incongruent_total == (12 if level else 0))
			assert(data.stroop_cost_ms == (150 if level else null))
			assert(data.stddev_ms == (75 if level else 0) or is_equal_approx(data.stddev_ms,75.0))
			var saved = game.finish(now)
			assert(saved)
			var entry = JSON.parse_string(FileAccess.get_file_as_string(game.results.last_path))
			assert(entry.score == 230 and entry.incorrect == 1 and entry.settings.language == locale)
	print("PASS 9")
	quit()
