local SM_Common_AffinityInteractionUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_AffinityInteractionUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AffinityInteractionUI/SMC_Common_AffinityInteractionUI"):New()
SM_Common_AffinityInteractionUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AffinityInteractionUI/SL_Common_AffinityInteractionUI"):New()

function SM_Common_AffinityInteractionUI:OnConstruct()
  self.AnimationListUISystem = nil
end

function SM_Common_AffinityInteractionUI:OnInitialize(MainModuleConfig)
  self.AnimationListUISystem = self:GetSubModuleSystem("AffinityAnimationListUI")
  if not self.AnimationListUISystem then
    _SP.Logger.LogWarn("[AffinityInteractionUI] SM_Common_AffinityInteractionUI:OnInitialize AnimationListUISystem is nil")
  end
end

function SM_Common_AffinityInteractionUI:OnUnInitialize()
end

return SM_Common_AffinityInteractionUI
