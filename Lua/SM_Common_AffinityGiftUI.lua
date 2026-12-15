local SM_Common_AffinityGiftUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AffinityGiftUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AffinityGiftUI/SMC_Common_AffinityGiftUI"):New()
SM_Common_AffinityGiftUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AffinityGiftUI/SL_Common_AffinityGiftUI"):New()

function SM_Common_AffinityGiftUI:OnConstruct(MainModuleConfig)
end

function SM_Common_AffinityGiftUI:OnInitialize(MainModuleConfig)
  self.SendGiftUISystem = self:GetSendGiftUISystem()
end

function SM_Common_AffinityGiftUI:OnUnInitialize()
end

function SM_Common_AffinityGiftUI:NeedAutoTickSystem()
  return true
end

function SM_Common_AffinityGiftUI:GetSendGiftUISystem()
  return self:GetSubModuleSystem("SendGiftUI")
end

function SM_Common_AffinityGiftUI:ReqEnterSendGiftFlow()
  self.SendGiftUISystem:ReqEnterSendGiftFlow()
end

function SM_Common_AffinityGiftUI:ReqExitSendGiftFlow()
  self.SendGiftUISystem:ReqExitSendGiftFlow()
end

function SM_Common_AffinityGiftUI:GetPreviewUIAffinityProgressData(GiftItemList)
  return self.SendGiftUISystem:GetPreviewUIAffinityProgressData(GiftItemList)
end

function SM_Common_AffinityGiftUI:IsBreakTaskFinished(BreakTaskID)
  return self.SendGiftUISystem:IsBreakTaskFinished(BreakTaskID)
end

function SM_Common_AffinityGiftUI:GetBoolPlayingHideUI()
  return self.SendGiftUISystem:GetBoolPlayingHideUI()
end

return SM_Common_AffinityGiftUI
