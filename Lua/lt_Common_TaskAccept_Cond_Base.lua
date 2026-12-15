local lt_Common_TaskAccept_Cond_Base = {}
local SubModuleConfig = require("Module/CommonSubModule/SubModule_TaskAcceptSystem/SMC_Common_TaskAcceptSystem")

function lt_Common_TaskAccept_Cond_Base:OnConstruct(parentSystem, tableData)
  self.ParentSystem = parentSystem
  self.ConditionID = tableData.ID
  self.conditionData = tableData
  self.ListenTask = {}
  self.ParentAction = {}
  self.ParentAction.ActionID = self.ConditionID
  self.bNeedTickLC = false
  self:OnInitialize_CallFromBase(tableData.ConditionParams)
  if self.bNeedTickLC then
    _SP.Logger.Log("LC-TaskAccept_Cond_Base: Register Tick Begin")
    self.ParentSystem.TickManager:RegisterTickObject(self)
    _SP.Logger.Log("LC-TaskAccept_Cond_Base: Register Tick End")
  end
end

function lt_Common_TaskAccept_Cond_Base:OnConditionEnd_Base()
  self.ParentSystem:Req_AcceptCondUpdate(self.ConditionID)
  if self.bNeedTickLC then
    self.ParentSystem.TickManager:UnRegisterTickObject(self)
    self.bNeedTickLC = false
  end
  self:OnUnInitialize_Base()
end

function lt_Common_TaskAccept_Cond_Base:AppendListenTask(taskType, taskID)
  if nil ~= taskID and nil ~= taskType then
    self.ListenTask[taskID] = {TaskType = taskType, TaskID = taskID}
  end
end

function lt_Common_TaskAccept_Cond_Base:OnCoreTick_ActionBase(DeltaTime)
  self:OnCoreTick(DeltaTime)
end

function lt_Common_TaskAccept_Cond_Base:OnCoreTick(DeltaTime)
end

function lt_Common_TaskAccept_Cond_Base:OnInitialize_CallFromBase(ParamsMap)
end

function lt_Common_TaskAccept_Cond_Base:OnUnInitialize_Base()
  self:OnUnInitialize_CallFromBase()
end

function lt_Common_TaskAccept_Cond_Base:OnUnInitialize_CallFromBase()
end

return lt_Common_TaskAccept_Cond_Base
