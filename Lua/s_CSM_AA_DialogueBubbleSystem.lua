local s_CSM_AA_DialogueBubbleSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AA_DialogueBubbleSystem:OnConstruct()
  self.RegisteredList = {}
  self.SceneWidgetSubModule = nil
  self.bGloballyHidden = false
  self.CoreTickHandle = nil
end

function s_CSM_AA_DialogueBubbleSystem:OnInitialize()
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.BubbleEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCBubble, self, self.OnBubbleEnableStateChanged)
  end
end

function s_CSM_AA_DialogueBubbleSystem:OnBubbleEnableStateChanged(bDisable)
  self:SetGloballyHidden(bDisable)
end

function s_CSM_AA_DialogueBubbleSystem:SetGloballyHidden(bSet)
  if self.bGloballyHidden == bSet then
    return
  end
  self.bGloballyHidden = bSet
  if bSet then
    local SceneWidgetSubModule = self:GetSceneWidgetSubModule()
    for InstanceID, Data in pairs(self.RegisteredList) do
      if SceneWidgetSubModule and Data.WidgetCompID and Data.WidgetCompID > 0 then
        SceneWidgetSubModule:RequestDestroySceneWidget(Data.WidgetCompID)
      end
      Data.WidgetCompID = 0
      Data.RemainingTime = 0
    end
  end
end

function s_CSM_AA_DialogueBubbleSystem:StartTick()
  if self.CoreTickHandle then
    return
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_AA_DialogueBubbleSystem:StopTick()
  if not self.CoreTickHandle then
    return
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
end

function s_CSM_AA_DialogueBubbleSystem:OnCoreTick(DeltaTime)
  local bAnyActive = false
  for InstanceID, Data in pairs(self.RegisteredList) do
    if not Data.bExpired and Data.WidgetCompID and Data.WidgetCompID > 0 then
      bAnyActive = true
      Data.RemainingTime = Data.RemainingTime - DeltaTime
      if Data.RemainingTime <= 0 then
        if Data.CurrentShowIndex >= #Data.Config then
          local SceneWidgetSubModule = self:GetSceneWidgetSubModule()
          if SceneWidgetSubModule then
            SceneWidgetSubModule:RequestDestroySceneWidget(Data.WidgetCompID)
          end
          Data.WidgetCompID = 0
          Data.bExpired = true
        else
          Data.CurrentShowIndex = Data.CurrentShowIndex + 1
          Data.RemainingTime = Data.Config[Data.CurrentShowIndex].PlayTime
          self:RefreshBubbleText(Data.WidgetCompID)
        end
      end
    end
  end
  if not bAnyActive then
    self:StopTick()
  end
end

function s_CSM_AA_DialogueBubbleSystem:ShowBubble(InstanceID, Data)
  if self.bGloballyHidden then
    return
  end
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  if Data.CurrentState == SubModuleConfig.InteractState then
    return
  end
  local SceneWidgetSubModule = self:GetSceneWidgetSubModule()
  if not SceneWidgetSubModule then
    return
  end
  local WidgetCompID = SceneWidgetSubModule:CreateSceneWidget(27, UE.ESPActorType.e_at_Interacting, InstanceID)
  if not WidgetCompID or WidgetCompID <= 0 then
    return
  end
  Data.WidgetCompID = WidgetCompID
  local ShowZOffset = Data.Config[Data.CurrentShowIndex].ShowZOffset
  if ShowZOffset and 0 ~= ShowZOffset then
    SceneWidgetSubModule:SetSceneWidgetLocation(Data.WidgetCompID, 0, 0, ShowZOffset)
  end
  Data.RemainingTime = Data.Config[Data.CurrentShowIndex].PlayTime
  self:StartTick()
end

function s_CSM_AA_DialogueBubbleSystem:RefreshBubbleText(WidgetCompID)
  local SceneWidgetSubModule = self:GetSceneWidgetSubModule()
  if not SceneWidgetSubModule then
    return
  end
  local CreateSystem = SceneWidgetSubModule:GetSubModuleSystem("SceneWidgetCreateSystem")
  if not CreateSystem then
    return
  end
  local Controller = CreateSystem.Controllers[WidgetCompID]
  if Controller and Controller.UpdateText then
    Controller:UpdateText()
  end
end

function s_CSM_AA_DialogueBubbleSystem:OnUnInitialize()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  local InstanceIDList = {}
  for InstanceID, _ in pairs(self.RegisteredList) do
    table.insert(InstanceIDList, InstanceID)
  end
  for _, InstanceID in ipairs(InstanceIDList) do
    self:OnAssistantRemoved(InstanceID)
  end
  self.RegisteredList = {}
  if self.BubbleEnableHandle and self.SystemStateObserver then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.BubbleEnableHandle)
    self.BubbleEnableHandle = nil
    self.SystemStateObserver = nil
  end
end

function s_CSM_AA_DialogueBubbleSystem:GetSceneWidgetSubModule()
  if self.SceneWidgetSubModule == nil then
    self.SceneWidgetSubModule = self.ParentSubModule:GetOtherSubModule("SceneWidgetManager")
    if self.SceneWidgetSubModule == nil then
      _SP.Logger.LogWarn("s_CSM_AA_DialogueBubbleSystem: SceneWidgetSubModule is nil")
      return nil
    end
  end
  return self.SceneWidgetSubModule
end

function s_CSM_AA_DialogueBubbleSystem:GetBubbleConfigFromTable(InteractingEntityID)
  local AffinityCharTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if not AffinityCharTable then
    return nil
  end
  for _, Row in pairs(AffinityCharTable) do
    if Row.InteractID == InteractingEntityID then
      return Row
    end
  end
  return nil
end

function s_CSM_AA_DialogueBubbleSystem:OnAssistantCreated(InteractingEntityID, InstanceID, Location, CurrentState)
  if self.RegisteredList[InstanceID] then
    return
  end
  local CharRow = self:GetBubbleConfigFromTable(InteractingEntityID)
  if not (CharRow and CharRow.DialogueContent1ID) or 0 == #CharRow.DialogueContent1ID then
    return
  end
  local DialogueContentID = CharRow.DialogueContent1ID
  local PlayTime = CharRow.DialoguePlayTime
  local ShowZOffset = CharRow.DialogueShowZOffset or 200
  if not PlayTime or #PlayTime < #DialogueContentID then
    _SP.Logger.LogWarn("s_CSM_AA_DialogueBubbleSystem:OnAssistantCreated DialoguePlayTime length mismatch, EntityID:%d", InteractingEntityID)
    return
  end
  local Config = {}
  for i = 1, #DialogueContentID do
    Config[i] = {
      DialogueContentID = DialogueContentID[i],
      PlayTime = PlayTime[i],
      ShowZOffset = ShowZOffset
    }
  end
  local Data = {}
  Data.InteractingEntityID = InteractingEntityID
  Data.WidgetCompID = 0
  Data.Config = Config
  Data.Location = Location
  Data.CurrentState = CurrentState
  Data.CurrentShowIndex = 1
  Data.bExpired = false
  Data.RemainingTime = 0
  self.RegisteredList[InstanceID] = Data
end

function s_CSM_AA_DialogueBubbleSystem:OnAssistantRemoved(InstanceID)
  local Data = self.RegisteredList[InstanceID]
  if not Data then
    return
  end
  local SceneWidgetSubModule = self:GetSceneWidgetSubModule()
  if SceneWidgetSubModule and Data.WidgetCompID and Data.WidgetCompID > 0 then
    SceneWidgetSubModule:RequestDestroySceneWidget(Data.WidgetCompID)
  end
  self.RegisteredList[InstanceID] = nil
end

function s_CSM_AA_DialogueBubbleSystem:OnAssistantStateChange(InstanceID, LastState, CurrentState)
  local Data = self.RegisteredList[InstanceID]
  if not Data then
    return
  end
  _SP.Logger.Log("[AssistantBubble] OnAssistantStateChange InstanceID:%d LastState:%d CurrentState:%d", InstanceID, LastState, CurrentState)
  Data.CurrentState = CurrentState
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  if LastState == SubModuleConfig.IdleState and CurrentState == SubModuleConfig.SayHiState then
    if Data.WidgetCompID and Data.WidgetCompID > 0 then
      local SceneWidgetSubModule = self:GetSceneWidgetSubModule()
      if SceneWidgetSubModule then
        SceneWidgetSubModule:RequestDestroySceneWidget(Data.WidgetCompID)
      end
      Data.WidgetCompID = 0
    end
    Data.CurrentShowIndex = 1
    Data.bExpired = false
    Data.RemainingTime = 0
    self:ShowBubble(InstanceID, Data)
  elseif CurrentState == SubModuleConfig.InteractState then
    local SceneWidgetSubModule = self:GetSceneWidgetSubModule()
    if SceneWidgetSubModule and Data.WidgetCompID and Data.WidgetCompID > 0 then
      SceneWidgetSubModule:RequestDestroySceneWidget(Data.WidgetCompID)
    end
    Data.WidgetCompID = 0
    Data.bExpired = true
  end
end

function s_CSM_AA_DialogueBubbleSystem:GetBubbleContentByWidgetCompID(WidgetCompID)
  if 0 == WidgetCompID then
    return 0
  end
  for _, Data in pairs(self.RegisteredList) do
    if Data.WidgetCompID == WidgetCompID then
      return Data.Config[Data.CurrentShowIndex].DialogueContentID
    end
  end
  return 0
end

return s_CSM_AA_DialogueBubbleSystem
