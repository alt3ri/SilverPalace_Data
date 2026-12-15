local s_CSM_GM_GMPreviewSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GM_GMPreviewSystem:OnConstruct()
end

function s_CSM_GM_GMPreviewSystem:OnInitialize()
end

function s_CSM_GM_GMPreviewSystem:OnUnInitialize()
end

function s_CSM_GM_GMPreviewSystem:OpenPreviewPanel(UMGName)
  self.ParentSubModule:OpenWidget(UMGName)
end

return s_CSM_GM_GMPreviewSystem
