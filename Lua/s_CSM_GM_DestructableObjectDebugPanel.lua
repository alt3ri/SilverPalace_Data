local s_CSM_GM_DestructableObjectDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GM_DestructableObjectDebugPanel:OnConstruct()
end

function s_CSM_GM_DestructableObjectDebugPanel:OnInitialize()
  self:UpdateGMPanel()
end

function s_CSM_GM_DestructableObjectDebugPanel:OnUnInitialize()
end

function s_CSM_GM_DestructableObjectDebugPanel:UpdateGMPanel()
  local DOSystem = self:GetOtherSubModule("DestructableObjectModule")
  if nil == DOSystem then
    return
  end
  local GMInfo = DOSystem:GetGMInfo()
  local InputLoadRadiusInfo = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local LoadRadiusBtnInfo = {
    "DestructableObj",
    "ChangeLoadRadius",
    self,
    self.OnChangeLoadRadius,
    {InputLoadRadiusInfo}
  }
  local InputDeactiveRadiusInfo = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local DeactiveRadiusBtnInfo = {
    "DestructableObj",
    "ChangeDeactiveRadius",
    self,
    self.OnChangeDeactiveRadius,
    {InputDeactiveRadiusInfo}
  }
  local InputFrameCreateNumInfo = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local FrameCreateNumInfo = {
    "DestructableObj",
    "ChangeFrameCreateNum",
    self,
    self.OnChangeFrameCreateNum,
    {InputFrameCreateNumInfo}
  }
  local InputFrameDestroyNum = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local FrameDestroyNumInfo = {
    "DestructableObj",
    "ChangeFrameDestroyNum",
    self,
    self.OnChangeFrameDestroyNum,
    {InputFrameDestroyNum}
  }
  local InputCreateInstanceUpdateTime = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local CreateInstanceUpdateTimeInfo = {
    "DestructableObj",
    "ChangeCreateInstanceUpdateTime",
    self,
    self.OnChangeCreateInstanceUpdateTime,
    {InputCreateInstanceUpdateTime}
  }
end

function s_CSM_GM_DestructableObjectDebugPanel:OnChangeLoadRadius(element1)
  local NumLoadRadius = tonumber(element1) or 0
  local DOSystem = self:GetOtherSubModule("DestructableObjectModule")
  if nil == DOSystem then
    return
  end
  DOSystem:SetLoadRadius(NumLoadRadius)
  self:UpdateGMPanel()
end

function s_CSM_GM_DestructableObjectDebugPanel:OnChangeDeactiveRadius(element1)
  local NumDeactiveRadius = tonumber(element1) or 0
  local DOSystem = self:GetOtherSubModule("DestructableObjectModule")
  if nil == DOSystem then
    return
  end
  DOSystem:SetDeactiveRadius(NumDeactiveRadius)
  self:UpdateGMPanel()
end

function s_CSM_GM_DestructableObjectDebugPanel:OnChangeFrameCreateNum(element1)
  local FrameCreateNum = tonumber(element1) or 0
  local DOSystem = self:GetOtherSubModule("DestructableObjectModule")
  if nil == DOSystem then
    return
  end
  DOSystem:SetCurrentFrameCreateNum(FrameCreateNum)
  self:UpdateGMPanel()
end

function s_CSM_GM_DestructableObjectDebugPanel:OnChangeFrameDestroyNum(element1)
  local FrameDestroyNum = tonumber(element1) or 0
  local DOSystem = self:GetOtherSubModule("DestructableObjectModule")
  if nil == DOSystem then
    return
  end
  DOSystem:SetCurrentFrameDestroyNum(FrameDestroyNum)
  self:UpdateGMPanel()
end

function s_CSM_GM_DestructableObjectDebugPanel:OnChangeCreateInstanceUpdateTime(element1)
  local CreateInstanceUpdateTime = tonumber(element1) or 0
  local DOSystem = self:GetOtherSubModule("DestructableObjectModule")
  if nil == DOSystem then
    return
  end
  DOSystem:SetCreateInstanceUpdateTime(CreateInstanceUpdateTime)
  self:UpdateGMPanel()
end

function s_CSM_GM_DestructableObjectDebugPanel:OnEnableChaos()
  local DOSystem = self:GetOtherSubModule("DestructableObjectModule")
  if nil == DOSystem then
    return
  end
  DOSystem:SetChaosEnable(true)
  self:UpdateGMPanel()
end

function s_CSM_GM_DestructableObjectDebugPanel:OnDisableChaos()
  local DOSystem = self:GetOtherSubModule("DestructableObjectModule")
  if nil == DOSystem then
    return
  end
  DOSystem:SetChaosEnable(false)
  self:UpdateGMPanel()
end

return s_CSM_GM_DestructableObjectDebugPanel
