extends Node2D

## One-shot gore burst spawned at the player's position on death.
## Frees itself once the burst is over (or earlier if the level reloads
## first). Emitters start disabled in the scene so the burst only plays when
## the effect is actually placed in the level. The death sound lives in the
## Audio autoload (Audio.play_die).

## Seconds the burst stays alive before freeing itself. Covers the longest
## particle lifetime plus some travel time.
const CLEANUP_DELAY := 2.0


func _ready() -> void:
	Audio.play_die()
	$Blood.emitting = true
	$Chunks.emitting = true
	await get_tree().create_timer(CLEANUP_DELAY).timeout
	queue_free()
