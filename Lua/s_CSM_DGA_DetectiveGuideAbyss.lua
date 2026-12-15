local s_CSM_DGA_DetectiveGuideAbyss = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DGA_DetectiveGuideAbyss:OnConstruct(waitingList)
  self.CurAbyssTabID = nil
  self.AbyssTabIDList = {}
  self.AbyssTabInfoMap = {}
  self.Delegate_OnTabSelected = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_InitDataFinish = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_DGA_DetectiveGuideAbyss:OnInitialize(waitingList)
  self:InitializeIconLoader()
  self.AbyssSystemModule = self:GetOtherSubModule("AbyssSystem")
  self.GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
end

function s_CSM_DGA_DetectiveGuideAbyss:OnUnInitialize()
  self:UnInitializeIconLoader()
end

function s_CSM_DGA_DetectiveGuideAbyss:OnClear(waitingList)
end

function s_CSM_DGA_DetectiveGuideAbyss:InitAsset(waitingList)
  local IconPathList = {}
  if #IconPathList > 0 then
    self.WaitingListHandle_AssetLoaded = waitingList:RegisterWaitingList("DetectiveGuideUI_Abyss-AssetLoaded")
    self:LoadIconList(IconPathList, self, self.OnAssetLoadedFinished)
  end
end

function s_CSM_DGA_DetectiveGuideAbyss:OnAssetLoadedFinished(DelegateID)
  if self.WaitingListHandle_AssetLoaded then
    self.WaitingListHandle_AssetLoaded:OnWaitingOver()
  end
end

function s_CSM_DGA_DetectiveGuideAbyss:OnTabInitialize()
  self.CurAbyssTabID = nil
  self.AbyssTabIDList = {}
  self.AbyssTabInfoMap = {}
  self:InitTabList()
  self.Delegate_InitDataFinish:ExecuteIfBind()
  local DetectiveGuideModule = self:GetOtherSubModule("DetectiveGuide")
  if not DetectiveGuideModule then
    _SP.Logger.LogError("s_CSM_DGD_DetectiveGuideDungeon:OnTabActive DetectiveGuideModule is nil")
    return
  end
  local SwitcherParams = DetectiveGuideModule:GetCurActiveParams()
  local SelectTabID = self.AbyssTabIDList[1]
  local PrevAbyssID
  if SwitcherParams then
    if SwitcherParams.SystemJump and _SP.SPUtil.CountTableNum(SwitcherParams.SystemJump) > 0 then
      local TabID = SwitcherParams.SystemJump.IntArgs[1]
      if TabID then
        SelectTabID = TabID
      end
    elseif SwitcherParams.TabID then
      SelectTabID = SwitcherParams.TabID
      PrevAbyssID = SwitcherParams.PrevAbyssID
    end
  end
  self:SelectTabByID(SelectTabID, PrevAbyssID)
  self.ViewModel:OpenWidget("UMG_DetectiveGuideUI_AbyssPanel_New_V2")
end

function s_CSM_DGA_DetectiveGuideAbyss:OnTabUnInitialize()
  self.CurAbyssTabID = nil
end

function s_CSM_DGA_DetectiveGuideAbyss:InitTabList()
  local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AbyssTabTable)
  if not TabTable then
    return {}
  end
  local TabList = {}
  for ID, Config in pairs(TabTable) do
    TabList[#TabList + 1] = ID
    self.AbyssTabInfoMap[ID] = {}
    self.AbyssTabInfoMap[ID].AbyssTabConfig = Config
    self.AbyssTabInfoMap[ID].AbyssIDList = self:GetAbyssIDListByTabID(ID, true)
  end
  table.sort(TabList, function(a, b)
    return TabTable[a].Priority < TabTable[b].Priority
  end)
  self.AbyssTabIDList = TabList
end

function s_CSM_DGA_DetectiveGuideAbyss:SelectTabByID(TabID, AbyssID)
  if self.CurAbyssTabID == TabID then
    return
  end
  self.CurAbyssTabID = TabID
  self.Delegate_OnTabSelected:ExecuteIfBind(TabID, AbyssID)
end

function s_CSM_DGA_DetectiveGuideAbyss:GetAbyssTabIDList()
  return self.AbyssTabIDList
end

function s_CSM_DGA_DetectiveGuideAbyss:GetCurAbyssTabID()
  return self.CurAbyssTabID
end

function s_CSM_DGA_DetectiveGuideAbyss:GetAbyssTabInfoMap()
  return self.AbyssTabInfoMap
end

function s_CSM_DGA_DetectiveGuideAbyss:GetAbyssUIConfigByAbyssID(AbyssID)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AbyssTable, AbyssID)
  if not Config then
    _SP.Logger.LogCfgError("C_AbyssTable", AbyssID, nil, "s_CSM_DGA_DetectiveGuideAbyss:GetAbyssUIConfigByAbyssID - C_AbyssTable not found, AbyssID=%s", tostring(AbyssID))
  end
  return Config
end

function s_CSM_DGA_DetectiveGuideAbyss:GetAbyssDataConfigByAbyssID(AbyssID)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssTable, AbyssID)
  if not Config then
    _SP.Logger.LogCfgError("P_AbyssTable", AbyssID, nil, "s_CSM_DGA_DetectiveGuideAbyss:GetAbyssDataConfigByAbyssID - P_AbyssTable not found, AbyssID=%s", tostring(AbyssID))
  end
  return Config
end

function s_CSM_DGA_DetectiveGuideAbyss:GetAbyssEndTimeByAbyssID(AbyssID)
  local AbyssInfo = self:GetAbyssInfoByAbyssID(AbyssID)
  if AbyssInfo and AbyssInfo.EndTime > 0 then
    return _SP.GameTimeClockSystem:GetFormattedTimeData(AbyssInfo.EndTime)
  end
end

function s_CSM_DGA_DetectiveGuideAbyss:IsAbyssHasCountdown(AbyssID)
  return self:GetAbyssEndTimeByAbyssID(AbyssID) ~= nil
end

function s_CSM_DGA_DetectiveGuideAbyss:GetRemainingTimeInSeconds(AbyssID)
  local CurrentServerTimeInSeconds = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds() or 0
  if not _SP.GameTimeClockSystem:IsServerTimeValid() or not CurrentServerTimeInSeconds then
    return 0
  end
  local AbyssInfo = self:GetAbyssInfoByAbyssID(AbyssID)
  if not AbyssInfo then
    _SP.Logger.LogWarn("s_CSM_DGA_DetectiveGuideAbyss:GetRemainingTimeInSeconds - AbyssInfo is nil, AbyssID=%s", tostring(AbyssID))
    return 0
  end
  local LastTime = AbyssInfo.EndTime - CurrentServerTimeInSeconds
  return LastTime
end

function s_CSM_DGA_DetectiveGuideAbyss:IsAbyssShouldShow(AbyssID)
  local Config = self:GetAbyssDataConfigByAbyssID(AbyssID)
  local UIConfig = self:GetAbyssUIConfigByAbyssID(AbyssID)
  if not Config or not UIConfig then
    return false
  end
  if Config.StartTime then
    if not _SP.GameTimeClockSystem:IsServerTimeValid() then
      return false
    end
    local StartTimeInSeconds = 0
    local CurrentServerTimeInSeconds = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or 0
    local AbyssInfo = self:GetAbyssInfoByAbyssID(AbyssID)
    if not AbyssInfo then
      return false
    end
    StartTimeInSeconds = AbyssInfo.StartTime
    if StartTimeInSeconds - CurrentServerTimeInSeconds > 0 then
      return false
    else
      return self:GetRemainingTimeInSeconds(AbyssID) > 0
    end
  end
  return true
end

function s_CSM_DGA_DetectiveGuideAbyss:IsAbyssLock(AbyssID)
  if self.GlobalEventModule then
    local AbyssDataConfig = self:GetAbyssDataConfigByAbyssID(AbyssID)
    if AbyssDataConfig and AbyssDataConfig.Condition then
      return not self.GlobalEventModule:IsUnlockConditionReached(AbyssDataConfig.Condition)
    end
  end
  return false
end

function s_CSM_DGA_DetectiveGuideAbyss:GetCurAbyssIDList()
  return self:GetAbyssIDListByTabID(self.CurAbyssTabID)
end

function s_CSM_DGA_DetectiveGuideAbyss:GetAbyssIDListByTabID(InTabID, bForceUpdate)
  if not InTabID then
    return {}
  end
  if not bForceUpdate and self.AbyssTabInfoMap[InTabID] and self.AbyssTabInfoMap[InTabID].AbyssIDList then
    return self.AbyssTabInfoMap[InTabID].AbyssIDList
  end
  local TabConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AbyssTabTable, InTabID)
  if not TabConfig or not TabConfig.ListID then
    _SP.Logger.LogCfgError("C_AbyssTabTable", InTabID, "ListID", "s_CSM_DGA_DetectiveGuideAbyss:GetCurAbyssIDList - C_AbyssTabTable not found ListID, TabID=%s", tostring(InTabID))
    return {}
  end
  local DisplayAbyssIDList = self.AbyssSystemModule:GetActiveAbyssList() or {}
  table.sort(DisplayAbyssIDList, function(a, b)
    return self:ComparedAbyss(a, b)
  end)
  self.AbyssTabInfoMap[InTabID].AbyssIDList = DisplayAbyssIDList
  return DisplayAbyssIDList
end

function s_CSM_DGA_DetectiveGuideAbyss:ComparedAbyss(ID_A, ID_B)
  local Config_A = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssTable, ID_A)
  local Config_B = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssTable, ID_B)
  if Config_A.EndTime and Config_B.EndTime then
    return self:GetRemainingTimeInSeconds(ID_A) < self:GetRemainingTimeInSeconds(ID_B)
  elseif Config_A.EndTime or Config_B.EndTime then
    return Config_A.EndTime ~= nil
  end
  return true
end

function s_CSM_DGA_DetectiveGuideAbyss:GetDeActiveParams()
  local Params = {}
  Params.TabID = self.CurAbyssTabID
  Params.PrevAbyssID = self.PrevAbyssID
  return Params
end

function s_CSM_DGA_DetectiveGuideAbyss:ShouldJumpAtStart()
  return false
end

function s_CSM_DGA_DetectiveGuideAbyss:GetRewardInfoListByAbyssID(InAbyssID)
  local AbyssUIConfig = self:GetAbyssUIConfigByAbyssID(InAbyssID)
  if not AbyssUIConfig or not AbyssUIConfig.AwardDisplay then
    return {}
  end
  local RewardInfoList = {}
  for _, v in pairs(AbyssUIConfig.AwardDisplay) do
    local ItemID, ItemNum = v:match("^(.-)=(.*)$")
    ItemID = tonumber(ItemID)
    ItemNum = tonumber(ItemNum) or 0
    if ItemID and ItemNum then
      local RewardInfo = {ItemID = ItemID, ItemNum = ItemNum}
      RewardInfoList[#RewardInfoList + 1] = RewardInfo
    end
  end
  return RewardInfoList
end

function s_CSM_DGA_DetectiveGuideAbyss:GetAbyssProgressInfoByAbyssID(AbyssID)
  local AbyssInfo = self:GetAbyssInfoByAbyssID(AbyssID)
  if AbyssInfo then
    local MaxProgress = _SP.SPUtil.CountTableNum(AbyssInfo.LayerList)
    local CurProgress = 0
    for _, LayerInfo in pairs(AbyssInfo.LayerList) do
      if LayerInfo.bPassed then
        CurProgress = CurProgress + 1
      end
    end
    return CurProgress, MaxProgress
  end
  return 0, 0
end

function s_CSM_DGA_DetectiveGuideAbyss:GetAbyssStarInfoByAbyssID(AbyssID)
  local AbyssInfo = self:GetAbyssInfoByAbyssID(AbyssID)
  if AbyssInfo then
    local TotalStar = _SP.SPUtil.CountTableNum(AbyssInfo.LayerList) * 3
    return AbyssInfo.StarTotal, TotalStar
  end
  return 0, 0
end

function s_CSM_DGA_DetectiveGuideAbyss:GetAbyssInfoByAbyssID(AbyssID)
  if self.AbyssSystemModule then
    return self.AbyssSystemModule:GetAbyssInfoByID(AbyssID)
  end
  return nil
end

function s_CSM_DGA_DetectiveGuideAbyss:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader("s_CSM_DGA_DetectiveGuideAbyss")
end

function s_CSM_DGA_DetectiveGuideAbyss:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_CSM_DGA_DetectiveGuideAbyss:LoadIcon(IconPath, LuaObject, Callback, ...)
  self.IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
end

function s_CSM_DGA_DetectiveGuideAbyss:LoadIconList(IconPathList, LuaObject, Callback, ...)
  self.IconLoader:LoadIconList(IconPathList, LuaObject, Callback, ...)
end

return s_CSM_DGA_DetectiveGuideAbyss
