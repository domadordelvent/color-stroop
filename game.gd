extends RefCounted

const COLORS = ["RED","BLUE","GREEN","YELLOW","PURPLE","ORANGE"]
const LEVELS = ["EASY","NORMAL","ADV"]
const SIZE = 24
const MIN_CORRECT = 3
var results := preload("res://session_results.gd").new("color_stroop")
var trials := []
var answers := []
var level: int
var language: String
var started: int
var onset := -1

func start(difficulty: int, locale: String, now: int):
	results.reset()
	level = difficulty
	language = locale
	started = now
	onset = -1
	answers.clear()
	trials.clear()
	var n := 6 if level == 2 else 4
	# Balance congruence independently within each task.
	var tasks := [[], []]
	for i in SIZE:
		var task := i % 2 if level == 2 else 0
		var ink := (i / 2) % n if level == 2 else i % n
		var same := level == 0 or i < SIZE / 2
		var word := ink if same else (ink + randi_range(1,n-1)) % n
		tasks[task].append({"ink":ink, "word":word})
	for pool in tasks:
		pool.shuffle()
	for i in SIZE:
		var rule := "word" if level == 2 and i % 2 else "ink"
		var trial: Dictionary = tasks[int(rule == "word")].pop_back()
		trial.rule = rule
		trials.append(trial)

func answer(choice: int, now: int) -> bool:
	if onset < 0 or results.finished: return false
	var trial: Dictionary = trials[answers.size()]
	var correct: bool = choice == trial[trial.rule]
	results.round_finished(correct)
	answers.append({"correct":correct, "same":trial.ink == trial.word,
		"ink":trial.rule == "ink", "ms":(now - onset)/1000.0})
	onset = -1
	return correct

func stats(rows: Array) -> Dictionary:
	var mean := 0.0
	var m2 := 0.0
	var right := 0
	for i in rows.size():
		var delta: float = rows[i].ms - mean
		mean += delta / (i + 1)
		m2 += delta * (rows[i].ms - mean)
		right += int(rows[i].correct)
	var n := rows.size()
	return {"total":n,"correct":right,"incorrect":n-right,"accuracy":100.0*right/maxi(n,1),
		"mean_ms":mean,"stddev_ms":sqrt(m2/maxi(n,1))}

func metrics(now: int) -> Dictionary:
	var data := stats(answers)
	data.duration_ms = (now-started)/1000.0
	var means := []
	for same in [true,false]:
		var group := answers.filter(func(a): return a.same == same)
		var ink := stats(group.filter(func(a): return a.ink and a.correct))
		var summary := stats(group)
		summary.correct_ink_count = ink.total
		summary.correct_ink_mean_ms = ink.mean_ms if ink.total else null
		var prefix := "congruent_" if same else "incongruent_"
		for key in summary:
			data[prefix + key] = summary[key]
		if ink.total >= MIN_CORRECT: means.append(ink.mean_ms)
	# Cognitive Results allows only non-negative metrics.
	data.stroop_cost_ms = null
	data.stroop_benefit_ms = null
	if means.size() == 2:
		var difference: float = means[1] - means[0]
		data.stroop_cost_ms = maxf(0, difference)
		data.stroop_benefit_ms = maxf(0, -difference)
	return data

func finish(now: int):
	onset = -1
	return results.finish_session(results.correct*10, metrics(now),
		{"difficulty":["easy","normal","advanced"][level],"language":language})
