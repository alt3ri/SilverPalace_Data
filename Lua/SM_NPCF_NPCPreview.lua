local SM_NPCF_NPCPreview = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_NPCF_NPCPreview.SubModuleConfig = _SP.MakeClass("Module/MainModule_NPCFlow/SM_NPCF_NPCPreview/SMC_NPCF_NPCPreview"):New()
SM_NPCF_NPCPreview.SystemListConfig = _SP.MakeClass("Module/MainModule_NPCFlow/SM_NPCF_NPCPreview/SL_NPCF_NPCPreview"):New()

function SM_NPCF_NPCPreview:OnInitialize(MainModuleConfig)
end

function SM_NPCF_NPCPreview:OnUnInitialize()
end

return SM_NPCF_NPCPreview
