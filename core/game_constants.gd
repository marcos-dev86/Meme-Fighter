class_name GameConstants
extends RefCounted
## Constantes globais do projeto. Sem estado, sem dependências.

const REFERENCE_SIZE := Vector2i(1280, 720)
const SUPPORTED_LANGUAGES: Array[String] = ["pt", "en", "es", "fr", "ja"]
const DEFAULT_LANGUAGE := "pt"

const BUS_MASTER := &"Master"
const BUS_MUSIC := &"Music"
const BUS_SFX := &"SFX"
const BUS_AMBIENT := &"Ambient"
