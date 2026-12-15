local HouseTargetType = _SP.DataManager.DataEnumTypeConfig.HouseTargetType
local s_BW_H_HouseTarget = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_H_HouseTarget:OnConstruct()
  self._targetDataTable = {}
  self._currentTargetGroupID = 0
  self.TargetValueChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TargetSatisfactionChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TargetGroupChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TargetGroupRewardResponseDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTargetJumpRegionDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTargetJumpHouseDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Handle_TargetFinishReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CLAIM_HOUSE_TARGET_GROUP_REWARD_RSP.cmd, self, self.OnRecv_TargetFinishReward)
  self.TargetTypeTable = {
    [HouseTargetType.Famous] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeFamous"):New(),
    [HouseTargetType.Positive] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypePositive"):New(),
    [HouseTargetType.Passenger] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypePassenger"):New(),
    [HouseTargetType.Money] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeMoney"):New(),
    [HouseTargetType.TotalSettleNum] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeSettle"):New(),
    [HouseTargetType.DispatchCharId] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeDispatch"):New(),
    [HouseTargetType.Revenue] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeRevenue"):New(),
    [HouseTargetType.Purchase] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypePurchase"):New(),
    [HouseTargetType.TaskFinish] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeTask"):New(),
    [HouseTargetType.SettleHouseId] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeEvent"):New(),
    [HouseTargetType.TotalEnterNum] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeTotalEnterNum"):New(),
    [HouseTargetType.EnterCharId] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeEnterCharID"):New(),
    [HouseTargetType.EnterHouseId] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeEnterHouseID"):New(),
    [HouseTargetType.BuyHouse] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeBuyHouse"):New(),
    [HouseTargetType.HouseUp] = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_House/ModuleSystem/TargetType/TargetTypeLevelUp"):New()
  }
end

function s_BW_H_HouseTarget:OnInitialize()
end

function s_BW_H_HouseTarget:OnUnInitialize()
  if self.Handle_TargetFinishReward then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_TargetFinishReward)
    self.Handle_TargetFinishReward = nil
  end
  self.TargetTypeTable = {}
  if self.TargetValueChangeDelegate then
    self.TargetValueChangeDelegate:RemoveAll()
    self.TargetValueChangeDelegate = nil
  end
  if self.TargetSatisfactionChangeDelegate then
    self.TargetSatisfactionChangeDelegate:RemoveAll()
    self.TargetSatisfactionChangeDelegate = nil
  end
  if self.TargetGroupChangeDelegate then
    self.TargetGroupChangeDelegate:RemoveAll()
    self.TargetGroupChangeDelegate = nil
  end
  if self.OnTargetJumpRegionDelegate then
    self.OnTargetJumpRegionDelegate:RemoveAll()
    self.OnTargetJumpRegionDelegate = nil
  end
  if self.OnTargetJumpHouseDelegate then
    self.OnTargetJumpHouseDelegate:RemoveAll()
    self.OnTargetJumpHouseDelegate = nil
  end
end

function s_BW_H_HouseTarget:OnOtherHouseSysInfoChange(HouseSysInfo)
  local NewGroupID = HouseSysInfo.cur_target_group
  local CompletedTargetList = HouseSysInfo.completed_target_list or {}
  local CompletedDict = {}
  for _, TargetID in ipairs(CompletedTargetList) do
    CompletedDict[TargetID] = true
  end
  if NewGroupID ~= self._currentTargetGroupID then
    local bNeedBroadCast = 0 ~= self._currentTargetGroupID
    self._currentTargetGroupID = NewGroupID
    self:InitGroupInfo(CompletedDict)
    if bNeedBroadCast then
      self.TargetGroupChangeDelegate:Broadcast(NewGroupID)
    end
    return
  end
  local TargetValueChangedList = {}
  local TargetSatisfactionChangedList = {}
  for EachTargetID, EachTargetInfo in pairs(self._targetDataTable) do
    local OldTargetValue = EachTargetInfo.TargetValue
    local OldSatisfaction = EachTargetInfo.bIsTargetSatisfied
    local NewTargetValue = self:GetTargetValue(EachTargetID)
    local NewSatisfaction = true == CompletedDict[EachTargetID]
    EachTargetInfo.TargetValue = NewTargetValue
    EachTargetInfo.bIsTargetSatisfied = NewSatisfaction
    if OldSatisfaction ~= NewSatisfaction then
      table.insert(TargetSatisfactionChangedList, EachTargetID)
    elseif OldTargetValue ~= NewTargetValue then
      table.insert(TargetValueChangedList, EachTargetID)
    end
  end
  if 0 ~= #TargetValueChangedList then
    self.TargetValueChangeDelegate:Broadcast(TargetValueChangedList)
  end
  if 0 ~= #TargetSatisfactionChangedList then
    self.TargetSatisfactionChangeDelegate:Broadcast(TargetSatisfactionChangedList)
  end
end

function s_BW_H_HouseTarget:OnRecv_SysChange(msg)
  self:OnOtherHouseSysInfoChange(msg.house_sys_info)
end

function s_BW_H_HouseTarget:Req_FinishTargetGroup()
  local CurrentGroupID = self._currentTargetGroupID
  for _, EachData in pairs(self._targetDataTable) do
    if EachData.TargetGroupID == CurrentGroupID and not EachData.bIsTargetSatisfied then
      _SP.Logger.Log("s_BW_H_HouseTarget:Req_FinishTargetGroup \231\155\174\230\160\135\231\187\132\229\134\133\229\173\152\229\156\168\230\156\170\229\174\140\230\136\144\231\155\174\230\160\135\239\188\140\230\151\160\230\179\149\232\175\183\230\177\130\229\174\140\230\136\144\231\155\174\230\160\135\231\187\132\239\188\140CurrentGroupID:" .. tostring(CurrentGroupID))
      return
    end
  end
  local reqBody = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CLAIM_HOUSE_TARGET_GROUP_REWARD_REQ, reqBody, false)
end

function s_BW_H_HouseTarget:OnRecv_TargetFinishReward(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseTarget:OnRecv_TargetFinishReward", msg.result)
    return
  end
  local TargetInfo = {}
  _SP.CopyTable(msg, TargetInfo)
  self.ParentSubModule:ShowTargetReward(TargetInfo)
end

function s_BW_H_HouseTarget:GetSingleTargetInfoConst(TargetID)
  local TargetInfo = self._targetDataTable[TargetID]
  if not TargetInfo then
    _SP.Logger.Log("s_BW_H_HouseTarget:GetSingleTargetInfoConst \231\155\174\230\160\135ID\229\175\185\229\186\148\231\154\132\231\155\174\230\160\135\228\191\161\230\129\175\228\184\141\229\173\152\229\156\168\239\188\140TargetID:" .. tostring(TargetID))
    return {}
  end
  return _SP.SPUtil.MakeDeepConst(TargetInfo)
end

function s_BW_H_HouseTarget:GetCurrentTargetInfoConst()
  return _SP.SPUtil.MakeDeepConst(self._targetDataTable)
end

function s_BW_H_HouseTarget:InitGroupInfo(CompletedDict)
  if 0 == self._currentTargetGroupID then
    _SP.Logger.Log("s_BW_H_HouseTarget:InitGroupInfo \229\189\147\229\137\141\231\155\174\230\160\135\231\187\132ID\230\151\160\230\149\136\239\188\140\230\151\160\230\179\149\229\136\157\229\167\139\229\140\150\231\155\174\230\160\135\231\187\132\230\149\176\230\141\174")
    return
  end
  local TargetTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTargetTable)
  self._targetDataTable = {}
  for EachTargetID, EachTargetData in pairs(TargetTable) do
    if EachTargetData.GroupID == self._currentTargetGroupID then
      local TargetInfo = {}
      TargetInfo.TargetID = EachTargetID
      TargetInfo.TargetGroupID = EachTargetData.GroupID
      TargetInfo.TargetType = EachTargetData.TargetType
      TargetInfo.TargetValue = self:GetTargetValue(EachTargetID)
      TargetInfo.bIsTargetSatisfied = true == CompletedDict[EachTargetID]
      self._targetDataTable[EachTargetID] = TargetInfo
    end
  end
end

function s_BW_H_HouseTarget:UpdateCurrentTargetInfo(NewGroupID, CompletedTargetList)
  if NewGroupID ~= self._currentTargetGroupID then
    local bNeedBroadCast = 0 ~= self._currentTargetGroupID
    self._currentTargetGroupID = NewGroupID
    self:InitGroupInfo()
    if bNeedBroadCast then
      self.TargetGroupChangeDelegate:Broadcast(NewGroupID)
    end
    return
  end
  local TargetValueChangedList = {}
  local TargetSatisfactionChangedList = {}
  for EachTargetID, EachTargetInfo in pairs(self._targetDataTable) do
    local OldTargetValue = EachTargetInfo.TargetValue
    local OldSatisfaction = EachTargetInfo.bIsTargetSatisfied
    local NewTargetValue = self:GetTargetValue(EachTargetID)
    local NewSatisfaction = true == CompletedTargetList[EachTargetID]
    EachTargetInfo.TargetValue = NewTargetValue
    EachTargetInfo.bIsTargetSatisfied = NewSatisfaction
    if OldSatisfaction ~= NewSatisfaction then
      table.insert(TargetSatisfactionChangedList, EachTargetID)
    elseif OldTargetValue ~= NewTargetValue then
      table.insert(TargetValueChangedList, EachTargetID)
    end
  end
  if 0 ~= #TargetValueChangedList then
    self.TargetValueChangeDelegate:Broadcast(TargetValueChangedList)
  end
  if 0 ~= #TargetSatisfactionChangedList then
    self.TargetSatisfactionChangeDelegate:Broadcast(TargetSatisfactionChangedList)
  end
end

function s_BW_H_HouseTarget:GetDescription(TargetID)
  local TargetTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTargetTable)
  local TargetData = TargetTable[TargetID]
  if not TargetData then
    _SP.Logger.Log("s_BW_H_HouseTarget:GetDescription \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135ID\229\175\185\229\186\148\231\154\132\231\155\174\230\160\135\230\149\176\230\141\174\239\188\140TargetID:" .. tostring(TargetID))
    return ""
  end
  local TargetTypeHandler = self.TargetTypeTable[TargetData.TargetType]
  if not TargetTypeHandler then
    _SP.Logger.Log("s_BW_H_HouseTarget:GetDescription \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135\231\177\187\229\158\139\229\175\185\229\186\148\231\154\132\229\164\132\231\144\134\231\177\187\239\188\140TargetType:" .. tostring(TargetData.TargetType))
    return ""
  end
  return TargetTypeHandler:GetDescription(TargetData)
end

function s_BW_H_HouseTarget:IsSatisfied(TargetID)
  local TargetData = self._targetDataTable[TargetID]
  if not TargetData then
    _SP.Logger.Log("s_BW_H_HouseTarget:IsSatisfied \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135ID\229\175\185\229\186\148\231\154\132\231\155\174\230\160\135\230\149\176\230\141\174\239\188\140TargetID:" .. tostring(TargetID))
    return false
  end
  return TargetData.bIsTargetSatisfied
end

function s_BW_H_HouseTarget:GetTargetValue(TargetID)
  local TargetTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTargetTable)
  local TargetData = TargetTable[TargetID]
  if not TargetData then
    _SP.Logger.Log("s_BW_H_HouseTarget:GetTargetValue \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135ID\229\175\185\229\186\148\231\154\132\231\155\174\230\160\135\230\149\176\230\141\174\239\188\140TargetID:" .. tostring(TargetID))
    return 0
  end
  local TargetTypeHandler = self.TargetTypeTable[TargetData.TargetType]
  if not TargetTypeHandler then
    _SP.Logger.Log("s_BW_H_HouseTarget:GetTargetValue \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135\231\177\187\229\158\139\229\175\185\229\186\148\231\154\132\229\164\132\231\144\134\231\177\187\239\188\140TargetType:" .. tostring(TargetData.TargetType))
    return 0
  end
  return TargetTypeHandler:GetTargetValue(TargetData)
end

function s_BW_H_HouseTarget:GetTargetProgressInfo(TargetID)
  local TargetTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTargetTable)
  local TargetData = TargetTable[TargetID]
  if not TargetData then
    _SP.Logger.Log("s_BW_H_HouseTarget:GetTargetProgressInfo \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135ID\229\175\185\229\186\148\231\154\132\231\155\174\230\160\135\230\149\176\230\141\174\239\188\140TargetID:" .. tostring(TargetID))
    return nil
  end
  local TargetTypeHandler = self.TargetTypeTable[TargetData.TargetType]
  if not TargetTypeHandler then
    _SP.Logger.Log("s_BW_H_HouseTarget:GetTargetProgressInfo \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135\231\177\187\229\158\139\229\175\185\229\186\148\231\154\132\229\164\132\231\144\134\231\177\187\239\188\140TargetType:" .. tostring(TargetData.TargetType))
    return nil
  end
  return TargetTypeHandler:GetTargetProgressInfo(TargetData)
end

function s_BW_H_HouseTarget:ShouldShowArrow(TargetID)
  local TargetInfo = self._targetDataTable[TargetID]
  if TargetInfo and TargetInfo.bIsTargetSatisfied then
    return false
  end
  local TargetTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTargetTable)
  local TargetData = TargetTable[TargetID]
  if not TargetData then
    _SP.Logger.Log("s_BW_H_HouseTarget:ShouldShowArrow \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135ID\229\175\185\229\186\148\231\154\132\231\155\174\230\160\135\230\149\176\230\141\174\239\188\140TargetID:" .. tostring(TargetID))
    return false
  end
  local TargetTypeHandler = self.TargetTypeTable[TargetData.TargetType]
  if not TargetTypeHandler then
    _SP.Logger.Log("s_BW_H_HouseTarget:ShouldShowArrow \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135\231\177\187\229\158\139\229\175\185\229\186\148\231\154\132\229\164\132\231\144\134\231\177\187\239\188\140TargetType:" .. tostring(TargetData.TargetType))
    return false
  end
  return TargetTypeHandler:ShouldShowArrow(TargetData)
end

function s_BW_H_HouseTarget:OnTargetClicked(TargetID)
  local TargetInfo = self._targetDataTable[TargetID]
  if TargetInfo and TargetInfo.bIsTargetSatisfied then
    return
  end
  local TargetTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTargetTable)
  local TargetData = TargetTable[TargetID]
  if not TargetData then
    _SP.Logger.Log("s_BW_H_HouseTarget:OnTargetClicked \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135ID\229\175\185\229\186\148\231\154\132\231\155\174\230\160\135\230\149\176\230\141\174\239\188\140TargetID:" .. tostring(TargetID))
    return
  end
  local TargetTypeHandler = self.TargetTypeTable[TargetData.TargetType]
  if not TargetTypeHandler then
    _SP.Logger.Log("s_BW_H_HouseTarget:OnTargetClicked \230\137\190\228\184\141\229\136\176\231\155\174\230\160\135\231\177\187\229\158\139\229\175\185\229\186\148\231\154\132\229\164\132\231\144\134\231\177\187\239\188\140TargetType:" .. tostring(TargetData.TargetType))
    return
  end
  TargetTypeHandler:OnClicked(TargetData)
end

function s_BW_H_HouseTarget:BroadcastJumpRegion(ZoneID)
  if self.OnTargetJumpRegionDelegate then
    self.OnTargetJumpRegionDelegate:Broadcast(ZoneID)
  end
end

function s_BW_H_HouseTarget:BroadcastJumpHouse(HouseID)
  if self.OnTargetJumpHouseDelegate then
    self.OnTargetJumpHouseDelegate:Broadcast(HouseID)
  end
end

function s_BW_H_HouseTarget:RegisterTargetJumpRegionDelegate(lua_object, callback, ...)
  return self.OnTargetJumpRegionDelegate:Register(lua_object, callback, ...)
end

function s_BW_H_HouseTarget:UnRegisterTargetJumpRegionDelegate(HandleID)
  if self.OnTargetJumpRegionDelegate then
    self.OnTargetJumpRegionDelegate:UnRegister(HandleID)
  end
end

function s_BW_H_HouseTarget:RegisterTargetJumpHouseDelegate(lua_object, callback, ...)
  return self.OnTargetJumpHouseDelegate:Register(lua_object, callback, ...)
end

function s_BW_H_HouseTarget:UnRegisterTargetJumpHouseDelegate(HandleID)
  if self.OnTargetJumpHouseDelegate then
    self.OnTargetJumpHouseDelegate:UnRegister(HandleID)
  end
end

function s_BW_H_HouseTarget:IsCurrentTargetGroupAllSatisfied()
  local CurrentGroupID = self._currentTargetGroupID
  for _, EachData in pairs(self._targetDataTable) do
    if EachData.TargetGroupID == CurrentGroupID and not EachData.bIsTargetSatisfied then
      return false
    end
  end
  return true
end

return s_BW_H_HouseTarget
