local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local s_CSM_HuntPosterSystem = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/SubSystems/s_Common_NormalConversationNPC")

function s_CSM_HuntPosterSystem:OnConstruct()
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.HuntPoster
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_HuntPosterTable
  self.FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  self.CurrentNPCs = {}
  self.InteractingObjectInstanceIDMapping = {}
  self.InstancePool = {}
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnNormalConversationNPCStateChange)
  self.OnFunctionalNPCTaskCommonKeyHandle = self.FunctionalNPCSystem.FunctionalNPCTaskCommonKeyNotify:Register(self, self.OnTaskCommonKeyExecute)
  self.OnFunctionalNPCSetStateHandle = self.FunctionalNPCSystem.FunctionalNPCSetStateNotify:Register(self, self.OnSetNPCState)
  self.OnDoCullingCheckHandle = self.FunctionalNPCSystem.DoCullingCheckNotify:Register(self, self.DoCullingCheck)
  self.FunctionalNPCSystem:RegisterOnGetTemplateData(self.FunctionalNPCType, self, self.GetNPCInfoID)
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self:InitDataTable()
  self.NoInteractiveEventKey = "HuntPoster_NoInteractive"
  self.bInitialized = false
  self.TemplateID2HuntPosterID = {}
end

function s_CSM_HuntPosterSystem:OnInitialize(WaitingList)
  s_CSM_HuntPosterSystem.Super.OnInitialize(self, WaitingList)
  self.bInitialized = true
  for _, NPCInst in pairs(self.CurrentNPCs) do
    if self:HasAcceptedHuntQuest(NPCInst) then
      self:StopInteractive(NPCInst)
    end
  end
end

function s_CSM_HuntPosterSystem:InitDataTable()
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntPosterTable)
end

function s_CSM_HuntPosterSystem:OnNormalConversationNPCStateChange(InstanceState, NPCData, Callback, ExtraInfo)
  s_CSM_HuntPosterSystem.Super.OnNormalConversationNPCStateChange(self, InstanceState, NPCData, Callback, ExtraInfo)
end

function s_CSM_HuntPosterSystem:OnInteractingObjectSpawnFinished(InstanceID, InteractingObjectInstanceID)
  s_CSM_HuntPosterSystem.Super.OnInteractingObjectSpawnFinished(self, InstanceID, InteractingObjectInstanceID)
  local NPCInst = self.CurrentNPCs[InstanceID]
  if NPCInst then
    self:UpdateHuntPosterID(NPCInst)
    if self.bInitialized and self:HasAcceptedHuntQuest(NPCInst) then
      self:StopInteractive(NPCInst)
    end
  end
end

function s_CSM_HuntPosterSystem:HasAcceptedHuntQuest(NPCInstance)
  local bHasAccept = true
  local HuntModule = _SP.ModuleManager:GetSubModule("MonsterHunt")
  if HuntModule then
    local HuntPosterID = self.TemplateID2HuntPosterID[NPCInstance.TemplateData.ID]
    if type(HuntPosterID) == "number" then
      bHasAccept = HuntModule:IsHuntTargetAccepted(HuntPosterID)
    end
  else
    _SP.Logger.LogError("Invalid HuntModule")
  end
  return bHasAccept
end

function s_CSM_HuntPosterSystem:AcceptHuntQuest(HuntQuestID, InteractingObjectInstanceID)
  local Instance = self:GetNPCInstance(InteractingObjectInstanceID)
  if Instance then
    local HuntModule = _SP.ModuleManager:GetSubModule("MonsterHunt")
    if HuntModule then
      self:StopInteractive(Instance)
      HuntModule:ReqAcceptHunt(HuntQuestID, ProtoCommMacroEnum.EnmHuntAcceptType.ENM_HUNT_ACCEPT_TYPE_DIALOG)
    else
      _SP.Logger.LogError("Invalid HuntModule")
    end
  end
end

function s_CSM_HuntPosterSystem:StopInteractive(NPCInst)
  NPCInst.InteractingObjectHandle:SendLogicEvent(self.NoInteractiveEventKey)
  self.ParentSubModule:AddOverrideFunctionalNPCIcon(NPCInst.ID, nil, true)
end

function s_CSM_HuntPosterSystem:UpdateHuntPosterID(NPCInstance)
  local Value = self.TemplateID2HuntPosterID[NPCInstance.TemplateData.ID]
  if nil == Value then
    self.TemplateID2HuntPosterID[NPCInstance.TemplateData.ID] = true
    local AcceptHuntQuestType = _SP.DataManager.DataEnumTypeConfig.NormalConversationFunctionType.AcceptHuntQuest
    for _, FunctionTable in pairs(NPCInstance.FunctionTable) do
      if FunctionTable.Type == AcceptHuntQuestType then
        self.TemplateID2HuntPosterID[NPCInstance.TemplateData.ID] = FunctionTable.Param1
        break
      end
    end
  end
end

return s_CSM_HuntPosterSystem
