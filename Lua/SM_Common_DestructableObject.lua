local SM_Common_DestructableObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_DestructableObject.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DestructableObject/SMC_Common_DestructableObject"):New()
SM_Common_DestructableObject.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DestructableObject/SL_Common_DestructableObject"):New()

function SM_Common_DestructableObject:OnConstruct(MainModuleConfig)
end

function SM_Common_DestructableObject:OnInitialize(MainModuleConfig)
end

function SM_Common_DestructableObject:NeedAutoTickSystem()
  return true
end

function SM_Common_DestructableObject:OnUnInitialize()
end

function SM_Common_DestructableObject:SetLoadRadius(LoadRadius)
  self.SubSystems.s_common_DestructableObjectManager:SetLoadRadius(LoadRadius)
end

function SM_Common_DestructableObject:SetDeactiveRadius(DeactiveRadius)
  self.SubSystems.s_common_DestructableObjectManager:SetDeactiveRadius(DeactiveRadius)
end

function SM_Common_DestructableObject:SetChaosEnable(bEnable)
  self.SubSystems.s_common_DestructableObjectManager:SetChaosEnable(bEnable)
end

function SM_Common_DestructableObject:SetCurrentFrameCreateNum(InFrameCreateNum)
  self.SubSystems.s_common_DestructableObjectManager:SetCurrentFrameCreateNum(InFrameCreateNum)
end

function SM_Common_DestructableObject:SetCurrentFrameDestroyNum(InFrameDestroyNum)
  self.SubSystems.s_common_DestructableObjectManager:SetCurrentFrameDestroyNum(InFrameDestroyNum)
end

function SM_Common_DestructableObject:SetCreateInstanceUpdateTime(InTime)
  self.SubSystems.s_common_DestructableObjectManager:SetCreateInstanceUpdateTime(InTime)
end

function SM_Common_DestructableObject:GetGMInfo()
  local GMInfo = {}
  GMInfo.LoadRadius = self.SubSystems.s_common_DestructableObjectManager.LoadRadius
  GMInfo.DeactiveRadius = self.SubSystems.s_common_DestructableObjectManager.DeactiveRadius
  GMInfo.CreateInstanceUpdateTime = self.SubSystems.s_common_DestructableObjectManager.CreateInstanceUpdateTime
  GMInfo.FrameDestroyNum = self.SubSystems.s_common_DestructableObjectManager.FrameDestroyNum
  GMInfo.FrameCreateNum = self.SubSystems.s_common_DestructableObjectManager.FrameCreateNum
  GMInfo.bChaosEnable = self.SubSystems.s_common_DestructableObjectManager.bChaosEnable
  return GMInfo
end

return SM_Common_DestructableObject
