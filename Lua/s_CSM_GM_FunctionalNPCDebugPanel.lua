local s_CSM_GM_FunctionalNPCDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GM_FunctionalNPCDebugPanel:OnConstruct()
end

function s_CSM_GM_FunctionalNPCDebugPanel:OnInitialize()
  self.FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if self.FunctionalNPCModule == nil then
    return
  end
  self.FunctionalNPC = self.FunctionalNPCModule.SubSystems.FunctionalNPC
  self.MaxDistance = self.FunctionalNPC.ScaleLevelConfig.MaxDistance
  self.Hysteresis = self.FunctionalNPC.ScaleLevelConfig.MaxDistanceHysteresisOut
  self.CullingCheckInterval = self.FunctionalNPC.ScaleLevelConfig.CullingCheckInterval
  self.CurSetInstanceID = 0
  self.BubbleOffset = 0
  self.NPCIconOffset = 0
  local InputLimitDistance = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local InputLimitDistanceButtonInfo = {
    "FunctionalNPC",
    "ChangeLimitDistance",
    self,
    self.OnChangeLimitDistance,
    {InputLimitDistance}
  }
  local InputHysteresis = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local InputHysteresisButtonInfo = {
    "FunctionalNPC",
    "ChangeHysteresis",
    self,
    self.OnChangeHysteresis,
    {InputHysteresis}
  }
  local InputInterval = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local InputIntervalButtonInfo = {
    "FunctionalNPC",
    "ChangeInterval",
    self,
    self.OnChangeInterval,
    {InputInterval}
  }
  local InputNPCID = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local InputSetNPCID = {
    "FunctionalNPC",
    "NPCID",
    self,
    self.OnChangeSetNPCID,
    {InputNPCID}
  }
  local InputBubbleOffset = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local InputBubbleButtonInfo = {
    "FunctionalNPC",
    "ChangeBubbleOffset",
    self,
    self.OnChangeBubbleOffset,
    {InputBubbleOffset}
  }
  local InputNPCIconOffset = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local InputNPCIconButtonInfo = {
    "FunctionalNPC",
    "ChangeNPCIconOffset",
    self,
    self.OnChangeNPCIconOffset,
    {InputNPCIconOffset}
  }
end

function s_CSM_GM_FunctionalNPCDebugPanel:OnUnInitialize()
end

function s_CSM_GM_FunctionalNPCDebugPanel:OnChangeLimitDistance(element1)
  local NewDistance = tonumber(element1) or 1000
  self.MaxDistance = NewDistance
  self.FunctionalNPC.ScaleLevelConfig = {
    MaxDistance = self.MaxDistance,
    MaxDistanceHysteresisOut = self.Hysteresis,
    CullingCheckInterval = self.CullingCheckInterval
  }
  self.FunctionalNPC:RefreshCullingParameters()
end

function s_CSM_GM_FunctionalNPCDebugPanel:OnChangeHysteresis(element1)
  local NewHysteresis = tonumber(element1) or 1
  self.Hysteresis = NewHysteresis
  self.FunctionalNPC.ScaleLevelConfig = {
    MaxDistance = self.MaxDistance,
    MaxDistanceHysteresisOut = self.Hysteresis,
    CullingCheckInterval = self.CullingCheckInterval
  }
  self.FunctionalNPC:RefreshCullingParameters()
end

function s_CSM_GM_FunctionalNPCDebugPanel:OnChangeInterval(element1)
  local NewInterval = tonumber(element1) or 0.1
  self.CullingCheckInterval = NewInterval
  self.FunctionalNPC.ScaleLevelConfig = {
    MaxDistance = self.MaxDistance,
    MaxDistanceHysteresisOut = self.Hysteresis,
    CullingCheckInterval = self.CullingCheckInterval
  }
  self.FunctionalNPC:RefreshCullingParameters()
end

function s_CSM_GM_FunctionalNPCDebugPanel:OnChangeSetNPCID(element1)
  local NewInterval = tonumber(element1) or 0.1
  self.CurSetInstanceID = NewInterval
end

function s_CSM_GM_FunctionalNPCDebugPanel:OnChangeBubbleOffset(element1)
  local NewInterval = tonumber(element1) or 0.1
  self.BubbleOffset = NewInterval
  local NPCDialogueBubbleSystem = self.FunctionalNPC:GetSubModuleOtherSystem("NPCDialogueBubbleSystem")
  local NormalConversationSystem = self.FunctionalNPC:GetSubModuleOtherSystem("NormalConversationNPC")
  local Instance = NormalConversationSystem.CurrentNPCs[self.CurSetInstanceID]
  if Instance and NormalConversationSystem and NPCDialogueBubbleSystem and NPCDialogueBubbleSystem.RegisteredNPCList[Instance.InteractingObjectHandle.InteractingObjectInstanceID] then
    local Config = {}
    for i, v in ipairs(NPCDialogueBubbleSystem.RegisteredNPCList[Instance.InteractingObjectHandle.InteractingObjectInstanceID].Config) do
      Config[i] = {}
      Config[i].ID = v.ID
      Config[i].NPCTemplateID = v.NPCTemplateID
      Config[i].PlayOrder = v.PlayOrder
      Config[i].DialogueContentID = v.DialogueContentID
      Config[i].TargetState = v.TargetState
      Config[i].PlayTime = v.PlayTime
      Config[i].NextPlayTime = v.NextPlayTime
      Config[i].ShowDis = v.ShowDis
      Config[i].ShowZOffset = self.BubbleOffset
    end
    NPCDialogueBubbleSystem.RegisteredNPCList[Instance.InteractingObjectHandle.InteractingObjectInstanceID].Config = Config
  end
end

function s_CSM_GM_FunctionalNPCDebugPanel:OnChangeNPCIconOffset(element1)
  local NewInterval = tonumber(element1) or 0.1
  self.NPCIconOffset = NewInterval
  for CompID, InstanceID in pairs(self.FunctionalNPC.FunctionalNPCIconIDToInstance) do
    if InstanceID.ID == self.CurSetInstanceID then
      local SceneWidgetManagerModule = self.FunctionalNPC:GetOtherSubModule("SceneWidgetManager")
      if SceneWidgetManagerModule then
        SceneWidgetManagerModule:SetSceneWidgetLocation(CompID, 0, 0, self.NPCIconOffset)
        return
      end
    end
  end
end

return s_CSM_GM_FunctionalNPCDebugPanel
