local s_CSM_AchievementUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AchievementUI_Main:OnConstruct(waitingList)
  self.C_AchievementCategoryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AchievementCategoryTable)
  self.Data_Module = self:GetOtherSubModule("Achievement")
  self.Data_Module:InitNetData(waitingList)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function s_CSM_AchievementUI_Main:OnInitialize(waitingList)
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.AchievementMainUI)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
    self.SysControlHandle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.SysControlHandle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  self:InitData()
end

function s_CSM_AchievementUI_Main:OnUnInitialize()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionLoad()
    self.SysControlHandle:UnRegisterOnSystemFunctionUnLoad()
    self.SysControlHandle = nil
  end
end

function s_CSM_AchievementUI_Main:OnSystemFuncActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self.ParentSubModule:OpenWidget("UMG_Achievement_Main")
end

function s_CSM_AchievementUI_Main:OnSystemFuncDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_Achievement_Main")
end

function s_CSM_AchievementUI_Main:OnSystemFunctionLoad(Params, WaitingList)
  if not self.Data_Module or not self.Data_Module:IsNetDataValid() then
    _SP.Logger.LogWarn("s_CSM_AchievementUI_Main:OnSystemFunctionLoad data module or net data is not valid, exit system")
    self:TryExitSystem()
  end
end

function s_CSM_AchievementUI_Main:OnSystemFunctionUnLoad(Params)
end

function s_CSM_AchievementUI_Main:TryExitSystem()
  self:SetSkipEntryCommonOut(false)
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_AchievementUI_Main:InitData()
  self.LevelOneIdSort = {}
  local P_AchievementCategoryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AchievementCategoryTable)
  if P_AchievementCategoryTable then
    local Index = 0
    for _, v in pairs(P_AchievementCategoryTable) do
      local CategoryInfo = self.Data_Module:GetCategoryInfo(v.ID)
      if CategoryInfo then
        Index = Index + 1
        self.LevelOneIdSort[Index] = CategoryInfo.ID
      end
    end
    table.sort(self.LevelOneIdSort, function(a, b)
      return self.C_AchievementCategoryTable[a].Sort < self.C_AchievementCategoryTable[b].Sort
    end)
  end
end

function s_CSM_AchievementUI_Main:IsExistClaimableReward()
  local GroupReward2, GroupReward3 = self.Data_Module:GetAllClaimableAchievement()
  GroupReward2 = GroupReward2 or {}
  GroupReward3 = GroupReward3 or {}
  if #GroupReward2 > 0 or #GroupReward3 > 0 then
    return true
  end
end

function s_CSM_AchievementUI_Main:ReqAllClaimableReward()
  local GroupReward2, GroupReward3 = self.Data_Module:GetAllClaimableAchievement()
  self.Data_Module:ReqClaimAchievement(GroupReward2, GroupReward3)
end

function s_CSM_AchievementUI_Main:GetAchievementSumStr()
  local Achievement_Sum, Achievement_RareHigh, Achievement_RareMiddle, Achievement_RareLow = self.Data_Module:GetAchievementSum()
  return tostring(Achievement_Sum), tostring(Achievement_RareHigh), tostring(Achievement_RareMiddle), tostring(Achievement_RareLow)
end

function s_CSM_AchievementUI_Main:GetLevelOneIdSort()
  return self.LevelOneIdSort
end

function s_CSM_AchievementUI_Main:GetAchievementItemInfoByIndexN(IndexN)
  local ItemId = self.LevelOneIdSort[IndexN]
  if not ItemId then
    return nil
  end
  local ItemInfo = {
    NameId = 0,
    PercentStr = "",
    IconPath = "",
    IconSelectPath = "",
    IconHoverPath = "",
    TabIconPath = ""
  }
  local CategoryInfo = self.Data_Module:GetCategoryInfo(ItemId)
  if CategoryInfo then
    local PercentN = CategoryInfo.Progress * 100 / CategoryInfo.Total
    PercentN = math.floor(PercentN)
    ItemInfo.PercentStr = tostring(PercentN) .. "%"
  end
  local C_Info = self.C_AchievementCategoryTable[ItemId]
  if C_Info then
    ItemInfo.NameId = C_Info.Name
    ItemInfo.IconPath = C_Info.MainIcon or ""
    ItemInfo.IconSelectPath = C_Info.MainIconSelect or ""
    ItemInfo.IconHoverPath = C_Info.MainIconHover or ""
    ItemInfo.TabIconPath = C_Info.TabIcon or ""
  end
  return ItemInfo
end

function s_CSM_AchievementUI_Main:GetTitleItemIconPathByIndexN(IndexN)
  local ItemId = self.LevelOneIdSort[IndexN]
  local IconPath = ""
  if ItemId then
    local C_Info = self.C_AchievementCategoryTable[ItemId]
    if C_Info then
      IconPath = C_Info.TabIcon or ""
    end
  end
  return IconPath
end

function s_CSM_AchievementUI_Main:GetTitleItemNameByIndexN(IndexN)
  local ItemId = self.LevelOneIdSort[IndexN]
  local NameStr = ""
  if ItemId then
    local C_Info = self.C_AchievementCategoryTable[ItemId]
    if C_Info then
      NameStr = _SP.MultiLanguageManager:GetLanguageTransData(C_Info.Name)
    end
  end
  return NameStr
end

function s_CSM_AchievementUI_Main:SetSkipEntryCommonOut(bSkip)
  local ViewModel = self.ParentSubModule:GetViewModel()
  local MainController = ViewModel and ViewModel:GetWidgetLuaObject("UMG_Achievement_Main")
  if not MainController then
    _SP.Logger.LogWarn("s_CSM_AchievementUI_Main:SetSkipEntryCommonOut main controller is nil")
    return
  end
  MainController:SetSkipEntryCommonOut(bSkip)
end

function s_CSM_AchievementUI_Main:EnterListUI(ItemIndexN)
  self:SetSkipEntryCommonOut(true)
  local SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("AchievementListUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAchievementListUI", {ItemIndexN = ItemIndexN}, false)
  if not SwitcherHandle then
    self:SetSkipEntryCommonOut(false)
  end
end

function s_CSM_AchievementUI_Main:TrackOnAchievementMainExposure()
  _SP.Logger.Log("s_CSM_AchievementUI_Main:TrackOnAchievementMainExposure")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Achievement_Main_Exposure")
  event_data.red_dot = self:GetMainRedDotActive() and "1" or "0"
  local sum, gold, silver, copper = self.Data_Module:GetAchievementSum()
  event_data.achievement_num = sum or 0
  event_data.gold_cup_num = gold or 0
  event_data.silver_cup_num = silver or 0
  event_data.copper_cup_num = copper or 0
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Achievement, _SP.TrackSystem.Config.SubCategoryType.Achievement_Main_Exposure, event_data)
end

function s_CSM_AchievementUI_Main:TrackOnAchievementMainClick(ButtonName, CategoryID)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Achievement_Main_Click")
  event_data.button_name = ButtonName
  if CategoryID then
    local CategoryInfo = self.Data_Module:GetCategoryInfo(CategoryID)
    local ProgressStr = "0"
    if CategoryInfo and CategoryInfo.Total > 0 then
      ProgressStr = tostring(math.floor(CategoryInfo.Progress * 100 / CategoryInfo.Total))
    end
    event_data.primary_achievement_id = tostring(CategoryID)
    event_data.primary_achievement_progress = ProgressStr
  end
  event_data.red_dot = self:GetMainRedDotActive() and "1" or "0"
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Achievement, _SP.TrackSystem.Config.SubCategoryType.Achievement_Main, event_data)
end

function s_CSM_AchievementUI_Main:GetMainRedDotActive()
  if self.RedDotUIModule then
    local LevelOneIdSort = self:GetLevelOneIdSort()
    for _, CategoryId in pairs(LevelOneIdSort) do
      if self.RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Achievement_CategoryTab_1, CategoryId) then
        return true
      end
    end
  end
  return false
end

return s_CSM_AchievementUI_Main
