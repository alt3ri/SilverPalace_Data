local SM_Common_WorldSkillTree = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WorldSkillTree.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_WorldSkillTree/SMC_Common_WorldSkillTree"):New()
SM_Common_WorldSkillTree.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_WorldSkillTree/SL_Common_WorldSkillTree"):New()

function SM_Common_WorldSkillTree:OnInitialize(MainModuleConfig)
end

function SM_Common_WorldSkillTree:OnUnInitialize()
end

function SM_Common_WorldSkillTree:OnProtocolErrorCode(ErrorCode)
  _SP.Logger.LogWarn("WorldSkillTree protocol error code: %s, message: %s", tostring(ErrorCode), _SP.NetWork:GetErrorMessage(ErrorCode))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(ErrorCode)
  end
end

function SM_Common_WorldSkillTree:IsNetworkRequestEnabled()
  if _SP.NetWork == nil then
    return false
  end
  return _SP.NetWork:IsNetMode() or nil ~= self:GetOtherSubModule("FakeNetWork")
end

function SM_Common_WorldSkillTree:Request_WorldSkillTreeData()
  local system = self:GetSubModuleSystem("TreeData")
  return nil ~= system and system:Request_WorldSkillTreeData() or false
end

function SM_Common_WorldSkillTree:Request_WorldSkillTreeUpgradeNode(node_id, tree_type)
  local system = self:GetSubModuleSystem("TreeData")
  return nil ~= system and system:Request_WorldSkillTreeUpgradeNode(node_id, tree_type) or false
end

function SM_Common_WorldSkillTree:GetTreeInfo(tree_type)
  local system = self:GetSubModuleSystem("TreeData")
  return nil ~= system and system:GetTreeInfo(tree_type) or nil
end

function SM_Common_WorldSkillTree:IsTreeDataReady()
  local system = self:GetSubModuleSystem("TreeData")
  return nil ~= system and system:IsTreeDataReady() or false
end

function SM_Common_WorldSkillTree:GetTreeSkillPoints(tree_type)
  local system = self:GetSubModuleSystem("TreeData")
  return nil ~= system and system:GetTreeSkillPoints(tree_type) or 0
end

function SM_Common_WorldSkillTree:GetTreeNodeCount(tree_type)
  local system = self:GetSubModuleSystem("TreeData")
  if nil == system then
    return 0, 0
  end
  return system:GetTreeNodeCount(tree_type)
end

function SM_Common_WorldSkillTree:RegisterTreeDataChangedDelegate(object, callback, ...)
  local system = self:GetSubModuleSystem("TreeData")
  return nil ~= system and system:RegisterTreeDataChangedDelegate(object, callback, ...) or nil
end

function SM_Common_WorldSkillTree:UnRegisterTreeDataChangedDelegate(bind_id)
  local system = self:GetSubModuleSystem("TreeData")
  if nil ~= system then
    system:UnRegisterTreeDataChangedDelegate(bind_id)
  end
end

function SM_Common_WorldSkillTree:RegisterUpgradeResultDelegate(object, callback, ...)
  local system = self:GetSubModuleSystem("TreeData")
  return nil ~= system and system:RegisterUpgradeResultDelegate(object, callback, ...) or nil
end

function SM_Common_WorldSkillTree:UnRegisterUpgradeResultDelegate(bind_id)
  local system = self:GetSubModuleSystem("TreeData")
  if nil ~= system then
    system:UnRegisterUpgradeResultDelegate(bind_id)
  end
end

return SM_Common_WorldSkillTree
