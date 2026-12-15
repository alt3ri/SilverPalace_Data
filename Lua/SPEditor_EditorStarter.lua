local SPEditor_EditorStarter = {}

function SPEditor_EditorStarter:OnInitialize(LevelPath, ModuleType)
  _SP.SceneManager:StartInEditor(LevelPath, ModuleType)
end

return SPEditor_EditorStarter
