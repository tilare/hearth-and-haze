class_name SpokenLine
extends Resource
## Something a character may say.

## What prompts it: a name the character's script uses (such as "chat" or "idle"), or any
## moment listed in codex.gd, which makes the character react to it on their own.
@export var topic: StringName
@export_multiline var text: String
## States from codex.gd that must all hold. Lines that need more are preferred.
@export var needs: Array[StringName] = []
