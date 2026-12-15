local s_BW_DLSUI_DungeonLevelSelectUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_DLSUI_DungeonLevelSelectUI:OnConstruct(waitingList)
  self.Delegate_UpdateTaskStateFightDesc = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_UpdateInfoBySysControl = _SP.DeclarationUtil.LuaDelegate()
  self.CurTypeVitalityCost = 0
  self.TypeLimitCountAll = 0
  self.CurDungeonLimitType = 0
  self.bExitAllowable = true
  self.CurDungeonGroupID = 0
  self.CurGroupIconPath = ""
  self.CurDungeonId = 0
  self.CurRecommendLevel = 0
  self.DungeonGroupUnlockState = {}
  self.BindCounter = 0
  self.AnimTimerTab = {}
  self.TickCountdownEventTab = {}
  self.DungeonListData = {}
  self.IsInDungeonFight = false
  self.CurBattleID = 0
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnInitialize(waitingList)
  self.IconLoader = _SP.UIManager:CreateIconLoader("DungeonLevelSelectUI")
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.DungeonsLvSelectUI,
    WidgetName = "UMG_DungeonLevelSelectUI_Main_V2"
  })
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self.FightDescNumSum = 0
  self.FightDescNumCur = 0
end

function s_BW_DLSUI_DungeonLevelSelectUI:SetDungeonTargetTextParam(...)
  local args = {
    ...
  }
  self.FightDescNumCur = args[1]
  self.FightDescNumSum = args[2]
  self.Delegate_UpdateTaskStateFightDesc:ExecuteIfBind()
end

function s_BW_DLSUI_DungeonLevelSelectUI:InitData(GroupID, DungeonsID)
  if GroupID then
    self.CurDungeonGroupID = GroupID
  elseif DungeonsID then
    local DungeonsClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonsID)
    if DungeonsClientTabInfo then
      self.CurDungeonGroupID = DungeonsClientTabInfo.DungeonGroupID
    else
      _SP.Logger.LogCfgError("C_RepeatableDungeonsClientTable", DungeonsID, nil, "s_BW_DLSUI_DungeonLevelSelectUI:InitData   Get C_RepeatableDungeonsClientTable info failed  By DungeonsID:%q", DungeonsID)
    end
  else
    _SP.Logger.LogWarn("s_BW_DLSUI_DungeonLevelSelectUI   OnSystemFuncActive  Params is nil")
  end
  self:SetGroupInfoByGroupID(self.CurDungeonGroupID)
  if DungeonsID then
    self.CurDungeonId = DungeonsID
  else
    self.CurDungeonId = nil
  end
  self.BindCounter = 0
  self.AnimTimerTab = {}
  self.TickCountdownEventTab = {}
  self:InitDungeonListData()
end

function s_BW_DLSUI_DungeonLevelSelectUI:SetGroupInfoByGroupID(GroupID)
  local DungeonsTypeTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  local DungeonsGroupTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable)
  if not DungeonsTypeTab or not DungeonsGroupTab then
    return
  end
  for ID, Info in pairs(DungeonsTypeTab) do
    local ItemListIdTab = Info.ListID
    for _, v in pairs(ItemListIdTab) do
      local IdNum = tonumber(v)
      IdNum = math.floor(IdNum)
      if GroupID == IdNum then
        local ItemInfo = DungeonsGroupTab[IdNum]
        if ItemInfo then
          self.CurGroupIconPath = Info.TabIcon
          self.CurDungeonLimitType, self.TypeLimitCountAll, self.CurTypeVitalityCost, self.bExitAllowable = self:GetCurDungeonsTypeInfo(Info.DungeonTypeInst)
        end
        return
      end
    end
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:InitDataByDungeonsSys(DungeonsID, DungeonsTypeInst)
  self:ChoseDifficultLevel(DungeonsID)
  local LimitType, LimitCount, VitalityCost, bExitAllowable = self:GetCurDungeonsTypeInfo(DungeonsTypeInst)
  self.CurDungeonLimitType = LimitType or self.CurDungeonLimitType
  self.CurTypeVitalityCost = VitalityCost or self.CurTypeVitalityCost
  self.TypeLimitCountAll = LimitCount or self.TypeLimitCountAll
  self.bExitAllowable = bExitAllowable or self.bExitAllowable
  self.BindCounter = 0
  self.AnimTimerTab = {}
  self.TickCountdownEventTab = {}
  local DungeonsClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonsID)
  self.CurDungeonGroupID = DungeonsClientTabInfo.DungeonGroupID
  self:InitDungeonListData()
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurDungeonsTypeInfo(DungeonTypeInst)
  local CurDungeonLimitType = 0
  local TypeLimitCountAll = 0
  local CurTypeVitalityCost = 0
  local bExitAllowable = true
  if DungeonTypeInst then
    local P_DungeonsTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable)
    if P_DungeonsTypeTable then
      local DungeonsTypeInfo = P_DungeonsTypeTable[DungeonTypeInst]
      if DungeonsTypeInfo then
        if DungeonsTypeInfo.LimitType ~= nil then
          CurDungeonLimitType = DungeonsTypeInfo.LimitType
        end
        if nil ~= DungeonsTypeInfo.LimitParam then
          TypeLimitCountAll = DungeonsTypeInfo.LimitParam
        end
        if nil ~= DungeonsTypeInfo.VitalityCost then
          CurTypeVitalityCost = DungeonsTypeInfo.VitalityCost
        end
        if nil ~= DungeonsTypeInfo.Exit then
          bExitAllowable = DungeonsTypeInfo.Exit
        end
      end
    end
  end
  return CurDungeonLimitType, TypeLimitCountAll, CurTypeVitalityCost, bExitAllowable
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnInitializeNetworkData(waitingList)
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnActive()
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnClear(waitingList)
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnUnInitialize()
  if self.WaitingHandle_LoadIcon then
    self.WaitingHandle_LoadIcon:OnWaitingOver()
    self.WaitingHandle_LoadIcon = nil
  end
  self.Delegate_UpdateTaskStateFightDesc:UnBind()
  self.Delegate_UpdateInfoBySysControl:UnBind()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:ParseParams(Params)
  local ParamsVars
  if Params.SwitcherParams then
    ParamsVars = Params.SwitcherParams
  else
    local FunctionParams = Params.ActiveParams or Params.LoadParams or {}
    if FunctionParams.active_reason then
      ParamsVars = FunctionParams.active_reason
    elseif FunctionParams.CommonJump then
      ParamsVars = FunctionParams.CommonJump.JumpArgs
    elseif FunctionParams.SystemJump then
      ParamsVars = FunctionParams.SystemJump.IntArgs
    end
  end
  if ParamsVars then
    self:InitData(ParamsVars[1], ParamsVars[2])
  end
  if self.HandleProxy then
    self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.DungeonsLvSelectUI)
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnSystemFunctionLoad(Params, WaitingList)
  self:ParseParams(Params)
  local C_RepeatableDungeonsClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  local IconPathList = {}
  for _, v in pairs(C_RepeatableDungeonsClientTable) do
    if v.DungeonGroupID == self.CurDungeonGroupID then
      IconPathList[#IconPathList + 1] = v.BackgroundPic
    end
  end
  if next(IconPathList) then
    self.WaitingHandle_LoadIcon = WaitingList:RegisterWaitingList("DungeonLevelSelectUI_LoadIcon")
    self.IconLoader:LoadIconList(IconPathList, self, self.OnLoadBackgroundIconFinish)
  elseif self.WaitingHandle_LoadIcon then
    self.WaitingHandle_LoadIcon:OnWaitingOver()
    self.WaitingHandle_LoadIcon = nil
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnLoadBackgroundIconFinish()
  if self.WaitingHandle_LoadIcon then
    self.WaitingHandle_LoadIcon:OnWaitingOver()
    self.WaitingHandle_LoadIcon = nil
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnSystemFunctionActive(Params)
  if self.GuideParams then
    self.GuideParams = nil
    return
  end
  self.GuideParams = nil ~= Params.ObserverParams and Params.ObserverParams.Guide_Highlight or nil
  if self.GuideParams then
    return
  end
  self.ViewModel:OpenWidget("UMG_DungeonLevelSelectUI_Main_V2")
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnSystemFunctionUpdate(Params, Reason)
  self:ParseParams(Params)
  self.Delegate_UpdateInfoBySysControl:ExecuteIfBind()
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnSystemFunctionDeActive(Params)
  if self.HandleProxy and self.HandleProxy:IsSwitcherParamsValuable() then
    local ActiveParams = {
      self.CurDungeonGroupID,
      self.CurDungeonId
    }
    self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.DungeonsLvSelectUI, ActiveParams)
  end
  self.HandleProxy = nil
  self.ViewModel:CloseWidget("UMG_DungeonLevelSelectUI_Main_V2")
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function s_BW_DLSUI_DungeonLevelSelectUI:InitDungeonListData()
  self.DungeonListData = {}
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if not DungeonsClientTab then
    return
  end
  local TabIndex = 0
  for DungeonId, DungeonInfo in pairs(DungeonsClientTab) do
    if DungeonInfo.DungeonGroupID and DungeonInfo.DungeonGroupID == self.CurDungeonGroupID then
      TabIndex = TabIndex + 1
      self.DungeonListData[TabIndex] = {
        DungeonId,
        DungeonInfo.Difficult,
        DungeonInfo.DifficultPic
      }
    end
  end
  table.sort(self.DungeonListData, function(a, b)
    return a[2] < b[2]
  end)
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetDungeonListData()
  return self.DungeonListData
end

function s_BW_DLSUI_DungeonLevelSelectUI:ChoseDifficultLevel(DungeonId)
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if DungeonsClientTab then
    local DungeonsInfo = DungeonsClientTab[DungeonId]
    if DungeonsInfo then
      self.CurDungeonId = DungeonId
      self.CurRecommendLevel = DungeonsInfo.RecommendLevel
    end
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurDungeonGroupInfo()
  local DungeonsGroupTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable)
  if DungeonsGroupTab then
    local DungeonsGroupTabInfo = DungeonsGroupTab[self.CurDungeonGroupID]
    if DungeonsGroupTabInfo then
      return DungeonsGroupTabInfo
    end
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurDungeonData()
  return self.CurDungeonId, self.CurTypeVitalityCost, self.CurRecommendLevel, self.CurDungeonLimitType, self.TypeLimitCountAll
end

function s_BW_DLSUI_DungeonLevelSelectUI:GeDungeonLimitData()
  return self.CurDungeonLimitType, self.TypeLimitCountAll
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurDungeonID()
  return self.CurDungeonId
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurDungeonTypeInstByID(DungeonId)
  if self.RepeatableDungeonSystemModule then
    local DungeonData = self.RepeatableDungeonSystemModule:GetDungeonData(DungeonId)
    if DungeonData then
      return DungeonData.DungeonTypeInstID
    end
  end
  return nil
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetSettlementSuccessBtnInfoByID(DungeonId)
  local IsShowNextLevel = false
  local IsHighestLevel = false
  local IsNextLevelUnlock = false
  local DungeonsGroupNameId
  local NextDungeonId = 0
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_BW_DLSUI_DungeonLevelSelectUI:GetSettlementSuccessBtnInfoByID GlobalEventModule not found")
    return false, 0
  end
  local DungeonsGroupTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, self.CurDungeonGroupID)
  if DungeonsGroupTabInfo then
    if DungeonsGroupTabInfo.DungeonSettlementConfirmAction == _SP.DataManager.DataEnumTypeConfig.DungeonSettlementConfirmAction.NextLevel then
      IsShowNextLevel = true
    end
    DungeonsGroupNameId = DungeonsGroupTabInfo.DungeonGroupName
  end
  local DungeonListLen = #self.DungeonListData
  if self.DungeonListData[DungeonListLen][1] == DungeonId then
    IsHighestLevel = true
  else
    for i = 1, DungeonListLen - 1 do
      if self.DungeonListData[i][1] == DungeonId then
        NextDungeonId = self.DungeonListData[i + 1][1]
        local DungeonInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, NextDungeonId)
        local P_DungeonsTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, NextDungeonId)
        if P_DungeonsTabInfo then
          IsNextLevelUnlock = DungeonInfo and DungeonInfo.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(DungeonInfo.UnlockCondition)
        end
      end
    end
  end
  return IsShowNextLevel, IsHighestLevel, IsNextLevelUnlock, DungeonsGroupNameId, NextDungeonId
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetExitAllowableVal()
  return self.bExitAllowable
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurTypeVitalityCost()
  return self.CurTypeVitalityCost
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurSelectDropID()
  return self.CurSelectDropID
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurRewardSelectedDropID(DungeonID)
  local DungeonsTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
  if not DungeonsTableInfo then
    _SP.Logger.Log("s_BW_DLSUI_DungeonLevelSelectUI:GetCurRewardSelectedDropID: Table P_RepeatableDungeonsTable Get DungeonsTableInfo Data is nil, DungeonId:%s", tostring(DungeonID))
    return 0, 1
  end
  local DropIndex = 1
  self.CurSelectDropID = DungeonsTableInfo.RewardDrop and DungeonsTableInfo.RewardDrop[DropIndex]
  if self.RepeatableDungeonSystemModule then
    local CurDungeonData = self.RepeatableDungeonSystemModule:GetDungeonData(DungeonID)
    if CurDungeonData and CurDungeonData.DropID then
      self.CurSelectDropID = CurDungeonData.DropID
      for i = 1, #DungeonsTableInfo.RewardDrop do
        if DungeonsTableInfo.RewardDrop[i] == CurDungeonData.DropID then
          DropIndex = i
        end
      end
    end
  end
  return self.CurSelectDropID, DropIndex
end

function s_BW_DLSUI_DungeonLevelSelectUI:RefreshDungeonUnLockState()
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_BW_DLSUI_DungeonLevelSelectUI:RefreshDungeonUnLockState GlobalEventModule not found")
    return 0
  end
  self.DungeonGroupUnlockState = {}
  local Len = #self.DungeonListData
  local P_DungeonsTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local DefaultSelectedIndex = 1
  for i = 1, Len do
    local IsUnLock = true
    local CurDungeonId = self.DungeonListData[i][1]
    if P_DungeonsTab and self.RepeatableDungeonSystemModule and P_DungeonsTab[CurDungeonId] and P_DungeonsTab[CurDungeonId].UnlockCondition then
      local DungeonInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, CurDungeonId)
      IsUnLock = DungeonInfo and DungeonInfo.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(DungeonInfo.UnlockCondition)
    end
    if self.CurDungeonId == CurDungeonId then
      DefaultSelectedIndex = i
    end
    self.DungeonGroupUnlockState[CurDungeonId] = IsUnLock
    if not self.CurDungeonId and IsUnLock then
      DefaultSelectedIndex = i
    end
  end
  return DefaultSelectedIndex
end

function s_BW_DLSUI_DungeonLevelSelectUI:IsDungeonUnLock(DungeonIdInt)
  if self.DungeonGroupUnlockState[DungeonIdInt] then
    return true
  else
    return false
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:SetIsInDungeonFight(IsTrue)
  self.IsInDungeonFight = IsTrue
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetIsInDungeonFight()
  return self.IsInDungeonFight
end

function s_BW_DLSUI_DungeonLevelSelectUI:SetCurBattleID(CurBattleID)
  if not CurBattleID then
    self.CurBattleID = self.CurBattleID or 0
  else
    self.CurBattleID = CurBattleID
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurGroupIconPath()
  return self.CurGroupIconPath
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetCurDungeonContinuousTimes()
  local ContinuousTimes = 0
  if self.RepeatableDungeonSystemModule and self.RepeatableDungeonSystemModule.GetDungeonData and self.GetCurDungeonID then
    local DungeonData = self.RepeatableDungeonSystemModule:GetDungeonData(self:GetCurDungeonID())
    ContinuousTimes = DungeonData and DungeonData.ContinuousTimes or 0
  end
  return ContinuousTimes
end

function s_BW_DLSUI_DungeonLevelSelectUI:GetTaskTransIdAndNumInFight()
  local C_DungeonsBattleTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable, self.CurBattleID)
  if C_DungeonsBattleTabInfo and C_DungeonsBattleTabInfo.BattleTarget then
    return C_DungeonsBattleTabInfo.BattleTarget, self.FightDescNumCur, self.FightDescNumSum
  else
    _SP.Logger.LogFormat("s_BW_DLSUI_DungeonLevelSelectUI:GetTaskTransIdInFight  get Table  C_RepeatableDungeonsBattleTable Data is nil   DungeonId:%d  CurBattleID:%d", self.CurDungeonId, self.CurBattleID)
  end
  return nil, self.FightDescNumCur, self.FightDescNumSum
end

function s_BW_DLSUI_DungeonLevelSelectUI:CloseThisWidget()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:HasNewDungeonLevel(DungeonGroupID)
  local DungeonGroupInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, DungeonGroupID)
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_BW_DLSUI_DungeonLevelSelectUI:HasNewDungeonLevel GlobalEventModule not found")
    return false, 0
  end
  local LatestDungeonIndex = 0
  if DungeonGroupInfo and DungeonGroupInfo.bHidden ~= true then
    local EnteredDungeonIDString = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.RepeatableDungeonsGroup, tostring(DungeonGroupID))
    local NewDungeonIDList = {}
    for i = 1, _SP.SPUtil.CountTableNum(self.DungeonListData) do
      local DungeonID = self.DungeonListData[i][1]
      local DungeonInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
      local bUnlocked = false
      if DungeonInfo then
        if DungeonInfo.UnlockCondition == nil then
          bUnlocked = true
        else
          bUnlocked = GlobalEventModule:IsUnlockConditionReached(DungeonInfo.UnlockCondition)
        end
      end
      if self.RepeatableDungeonSystemModule and bUnlocked and self.RepeatableDungeonSystemModule:IsDungeonFirstPass(DungeonID) and nil == string.find(EnteredDungeonIDString, tostring(DungeonID)) then
        table.insert(NewDungeonIDList, DungeonID .. "#")
        LatestDungeonIndex = i
      end
    end
    if #NewDungeonIDList > 0 then
      _SP.LocalCacheManager:SaveUserSetting(1, _SP.LocalCacheManager.SystemType.RepeatableDungeonsGroup, tostring(DungeonGroupID), EnteredDungeonIDString .. table.concat(NewDungeonIDList))
      return true, LatestDungeonIndex
    end
    _SP.Logger.Log("s_CSM_RDS_Common:HasNewDungeonLevel: No New DungeonGroup found")
  end
  return false, LatestDungeonIndex
end

function s_BW_DLSUI_DungeonLevelSelectUI:RequestMultiRewardActivityData()
  local MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  if MultiRewardActivityModule then
    local DungeonTypeID = self:GetCurDungeonTypeInstByID(self:GetCurDungeonID())
    local PlayType = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Dungeon
    MultiRewardActivityModule:RequestMultiRewardActivityData(PlayType, DungeonTypeID)
  else
    _SP.Logger.Log("s_BW_DLSUI_DungeonLevelSelectUI:RequestMultiRewardActivityData: MultiRewardActivityModule is nil!!!")
  end
end

function s_BW_DLSUI_DungeonLevelSelectUI:SetIconAsync(IconPath, IconObject, ImgWidget, ImgWidgetIconName)
  if not (IconPath and ImgWidget) or not ImgWidgetIconName then
    return
  end
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, ImgWidget, ImgWidgetIconName)
end

function s_BW_DLSUI_DungeonLevelSelectUI:OnLoadIcon(Texture, ImgWidget, ImgWidgetIconName)
  if nil == Texture then
    _SP.Logger.LogError("s_BW_DLSUI_DungeonLevelSelectUI:OnLoadIcon IconObject is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  if ImgWidget then
    local ImageWidget = ImgWidget[ImgWidgetIconName]
    if ImageWidget then
      ImageWidget:SetBrushFromTexture(Texture)
    end
  end
end

return s_BW_DLSUI_DungeonLevelSelectUI
