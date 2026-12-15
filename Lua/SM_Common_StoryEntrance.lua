local SM_Common_StoryEntrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_StoryEntrance.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StoryEntrance/SMC_Common_StoryEntrance"):New()
SM_Common_StoryEntrance.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_StoryEntrance/SL_Common_StoryEntrance"):New()

function SM_Common_StoryEntrance:OnConstruct(MainModuleConfig)
end

function SM_Common_StoryEntrance:OnInitialize(MainModuleConfig)
end

function SM_Common_StoryEntrance:OnUnInitialize()
end

function SM_Common_StoryEntrance:EnterGameplay(EntranceDataID, bResetProcess)
  self.SubSystems.StoryEntranceSystem:EnterGameplay(EntranceDataID, bResetProcess)
end

return SM_Common_StoryEntrance
