local s_CSM_GM_CollectionObjectDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GM_CollectionObjectDebugPanel:OnConstruct()
end

function s_CSM_GM_CollectionObjectDebugPanel:OnInitialize()
  self:GMAddDebugPanel()
end

function s_CSM_GM_CollectionObjectDebugPanel:OnUnInitialize()
end

function s_CSM_GM_CollectionObjectDebugPanel:OnCoreTick(DeltaTime)
end

function s_CSM_GM_CollectionObjectDebugPanel:GetSystemActiveState()
end

function s_CSM_GM_CollectionObjectDebugPanel:GMAddDebugPanel()
  local CollectionObjectSystem = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil == CollectionObjectSystem then
    return
  end
  local GMInfo = CollectionObjectSystem:GetGMInfo()
  local InputLoadRadiusInfo = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local LoadRadiusBtnInfo = {
    "CollectionObj",
    "ChangeLoadRadius",
    self,
    self.OnChangeLoadRadius,
    {InputLoadRadiusInfo}
  }
  local InputSkyLoadRadiusInfo = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local SkyLoadRadiusBtnInfo = {
    "CollectionObj",
    "ChangeSkyLoadRadius",
    self,
    self.OnChangeSkyLoadRadius,
    {InputSkyLoadRadiusInfo}
  }
  local InputCalcDistanceMaxNumInfo = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local CalcDistanceMaxNumInfo = {
    "CollectionObj",
    "ChangeMaxNum",
    self,
    self.OnChangeCalcDistanceMaxNum,
    {InputCalcDistanceMaxNumInfo}
  }
  local InputCalcDistanceTimeInterval = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local CalcDistanceTimeIntervalInfo = {
    "CollectionObj",
    "ChangeTimeInterval",
    self,
    self.OnChangeCalcDistanceTimeInterval,
    {InputCalcDistanceTimeInterval}
  }
end

function s_CSM_GM_CollectionObjectDebugPanel:OnChangeLoadRadius(element1)
  local NumLoadRadius = tonumber(element1) or 0
  local CollectionObjectSystem = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil == CollectionObjectSystem then
    return
  end
  CollectionObjectSystem:SetCollectObjLoadDist(NumLoadRadius)
  self:GMAddDebugPanel()
end

function s_CSM_GM_CollectionObjectDebugPanel:OnChangeSkyLoadRadius(element1)
  local NumSkyLoadRadius = tonumber(element1) or 0
  local CollectionObjectSystem = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil == CollectionObjectSystem then
    return
  end
  CollectionObjectSystem:SetSkyCollectObjLoadDist(NumSkyLoadRadius)
  self:GMAddDebugPanel()
end

function s_CSM_GM_CollectionObjectDebugPanel:OnChangeCalcDistanceMaxNum(element1)
  local NumCalcDistanceMaxNum = tonumber(element1) or 0
  local CollectionObjectSystem = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil == CollectionObjectSystem then
    return
  end
  CollectionObjectSystem:SetCalcDistanceMaxNum(NumCalcDistanceMaxNum)
  self:GMAddDebugPanel()
end

function s_CSM_GM_CollectionObjectDebugPanel:OnChangeCalcDistanceTimeInterval(element1)
  local NumStaticItemUpdateTime = tonumber(element1) or 1
  local CollectionObjectSystem = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil == CollectionObjectSystem then
    return
  end
  CollectionObjectSystem:SetCalcDistanceTimeInterval(NumStaticItemUpdateTime)
  self:GMAddDebugPanel()
end

function s_CSM_GM_CollectionObjectDebugPanel:OnShowDebugInfo()
  local CollectionObjectSystem = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil == CollectionObjectSystem then
    return
  end
  CollectionObjectSystem.bShowDebugCollectObjID = true
  self:GMAddDebugPanel()
end

function s_CSM_GM_CollectionObjectDebugPanel:OnHideDebugInfo()
  local CollectionObjectSystem = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if nil == CollectionObjectSystem then
    return
  end
  CollectionObjectSystem.bShowDebugCollectObjID = false
  self:GMAddDebugPanel()
end

return s_CSM_GM_CollectionObjectDebugPanel
