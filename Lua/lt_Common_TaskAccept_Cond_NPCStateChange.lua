local lt_Common_TaskAccept_Cond_NPCStateChange = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskAcceptSystem/AcceptCond/lt_Common_TaskAccept_Cond_Base")

function lt_Common_TaskAccept_Cond_NPCStateChange:OnInitialize_CallFromBase(ParamsMap)
  self.NPCInstanceID = math.floor(tonumber(ParamsMap[1] or 0))
  self.StateID = math.floor(tonumber(ParamsMap[2] or 0))
  self.FunctionalNPCModule = self.ParentSystem:GetOtherSubModule("FunctionalNPCModule")
  if self.FunctionalNPCModule ~= nil then
    self.BindID = self.FunctionalNPCModule:RegisterTaskNPCAccept(self, self.OnTaskAcceptNPCStateChange)
  end
end

function lt_Common_TaskAccept_Cond_NPCStateChange:OnUnInitialize_CallFromBase()
  if self.FunctionalNPCModule ~= nil and nil ~= self.BindID then
    self.FunctionalNPCModule:UnRegisterTaskNPCAccept(self.BindID)
  end
  self.FunctionalNPCModule = nil
  self.BindID = nil
  self.NPCInstanceID = nil
  self.StateID = nil
end

function lt_Common_TaskAccept_Cond_NPCStateChange:OnTaskAcceptNPCStateChange(instanceID, templateID, taskID)
  _SP.Logger.Log("lt_Common_TaskAccept_Cond_NPCStateChange:OnTaskNPCStateChange:%s - %s", tostring(instanceID), tostring(self.NPCInstanceID))
  if self.NPCInstanceID == instanceID then
    if self.BindID ~= nil then
      if nil ~= self.FunctionalNPCModule then
        self.FunctionalNPCModule:UnRegisterTaskNPCAccept(self.BindID)
        self.FunctionalNPCModule = nil
      end
      self.BindID = nil
    end
    _SP.Logger.Log("lt_Common_TaskAccept_Cond_NPCStateChange:OnTaskNPCStateChange: Finish")
    self:OnConditionEnd_Base()
  end
end

return lt_Common_TaskAccept_Cond_NPCStateChange
