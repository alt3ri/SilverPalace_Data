local SM_Common_WantedPosterTalent = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WantedPosterTalent.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterTalent/SMC_Common_WantedPosterTalent"):New()
SM_Common_WantedPosterTalent.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterTalent/SL_Common_WantedPosterTalent"):New()

function SM_Common_WantedPosterTalent:OnConstruct(MainModuleConfig)
  self.Delegate_OnTalentNodeStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnTalentNodePointChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnTalentResetChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TalentDataSys = self:GetSubModuleSystem("TalentData")
end

function SM_Common_WantedPosterTalent:OnInitialize(MainModuleConfig)
end

function SM_Common_WantedPosterTalent:OnUnInitialize()
  self.TalentDataSys = nil
end

function SM_Common_WantedPosterTalent:ReqActiveTalentNode(nodeID)
  if self.TalentDataSys ~= nil then
    return self.TalentDataSys:Req_ActiveTalentNode(nodeID)
  end
  return false
end

function SM_Common_WantedPosterTalent:ReqResetTalent(talentID)
  if self.TalentDataSys ~= nil then
    self.TalentDataSys:Req_ResetTalent(talentID)
  end
end

function SM_Common_WantedPosterTalent:Debug_PrintTalentInfo(talentID)
  if self.TalentDataSys ~= nil then
    self.TalentDataSys:Debug_PrintTalentInfo(talentID)
  end
end

function SM_Common_WantedPosterTalent:GetTalentRootNode(talentID)
  if self.TalentDataSys ~= nil and self.TalentDataSys.TalentInfo[talentID] then
    return self.TalentDataSys.TalentInfo[talentID].RootNode
  end
  return nil
end

function SM_Common_WantedPosterTalent:GetTalentAllNode(talentID)
  if self.TalentDataSys ~= nil then
    return self.TalentDataSys:GetTalentAllNode(talentID)
  end
  return nil
end

function SM_Common_WantedPosterTalent:GetTalentNodeNum(talentID)
  if nil ~= talentID and nil ~= self.TalentDataSys then
    return self.TalentDataSys:GetTalentNodeNum(talentID)
  end
  return 0, 0
end

function SM_Common_WantedPosterTalent:GetTalentNodeIns(talentID, nodeID)
  if self.TalentDataSys ~= nil then
    return self.TalentDataSys:GetTalentNodeInstance(talentID, nodeID)
  end
  return nil
end

function SM_Common_WantedPosterTalent:GetTalentNodeConfig(nodeID)
  if self.TalentDataSys ~= nil then
    return self.TalentDataSys.TalentNodeDataRawTable[nodeID]
  end
  return nil
end

function SM_Common_WantedPosterTalent:GetSettlementTalentPoint(talentID)
  if self.TalentDataSys ~= nil then
    local talentInfo = self.TalentDataSys:GetTalentInfo(talentID)
    if nil == talentInfo then
      return 0
    end
    return talentInfo.PreviousAddPoints
  end
  return 0
end

function SM_Common_WantedPosterTalent:GetTalentPointsNum(talentID)
  if self.TalentDataSys == nil then
    return 0, 0
  end
  local talentInfo = self.TalentDataSys:GetTalentInfo(talentID)
  if nil ~= talentInfo then
    return talentInfo.MaxPoints, talentInfo.Points
  end
  return 0, 0
end

function SM_Common_WantedPosterTalent:GetTalentPointsFull(talentID)
  if self.TalentDataSys == nil then
    return 0, 0
  end
  local talentInfo = self.TalentDataSys:GetTalentInfo(talentID)
  if nil ~= talentInfo then
    return talentInfo.MaxPoints, talentInfo.Points_used + talentInfo.Points
  end
  return 0, 0
end

function SM_Common_WantedPosterTalent:IsTalentPointMax(talentID)
  if self.TalentDataSys == nil then
    return false
  end
  local talentInfo = self.TalentDataSys:GetTalentInfo(talentID)
  if nil ~= talentInfo then
    return talentInfo.MaxPoints == talentInfo.Points_used + talentInfo.Points
  end
  return false
end

function SM_Common_WantedPosterTalent:GetTalentPointsMax(talentID)
  if self.TalentDataSys == nil then
    return 0
  end
  if nil == self.TalentDataSys.TalentNodeDataTable[talentID] then
    return 0
  end
  local maxPoints = 0
  for _, nodeData in pairs(self.TalentDataSys.TalentNodeDataTable[talentID]) do
    maxPoints = maxPoints + nodeData.NodeConsume
  end
  return maxPoints
end

function SM_Common_WantedPosterTalent:IsTalentUnlock(talentID)
  if self.TalentDataSys == nil then
    return false
  end
  return self.TalentDataSys:IsTalentUnlock(talentID)
end

function SM_Common_WantedPosterTalent:GetTalentCostItem(talentID)
  if self.TalentDataSys == nil then
    return 0
  end
  local talentCfg = self.TalentDataSys:GetTalentConfig(talentID)
  if nil ~= talentCfg then
    return talentCfg.ItemID
  end
  return 0
end

function SM_Common_WantedPosterTalent:RegisterTalentNodeStateDelegate(luaObject, callback)
  return self.Delegate_OnTalentNodeStateChanged:Register(luaObject, callback)
end

function SM_Common_WantedPosterTalent:UnRegisterTalentNodeStateDelegate(bindID)
  if self.Delegate_OnTalentNodeStateChanged then
    self.Delegate_OnTalentNodeStateChanged:UnRegister(bindID)
  end
end

function SM_Common_WantedPosterTalent:RegisterTalentNodePointDelegate(luaObject, callback)
  return self.Delegate_OnTalentNodePointChanged:Register(luaObject, callback)
end

function SM_Common_WantedPosterTalent:UnRegisterTalentNodePointDelegate(bindID)
  if self.Delegate_OnTalentNodePointChanged then
    self.Delegate_OnTalentNodePointChanged:UnRegister(bindID)
  end
end

function SM_Common_WantedPosterTalent:RegisterTalentResetDelegate(luaObject, callback)
  return self.Delegate_OnTalentResetChanged:Register(luaObject, callback)
end

function SM_Common_WantedPosterTalent:UnRegisterTalentResetDelegate(bindID)
  if self.Delegate_OnTalentResetChanged then
    self.Delegate_OnTalentResetChanged:UnRegister(bindID)
  end
end

return SM_Common_WantedPosterTalent
