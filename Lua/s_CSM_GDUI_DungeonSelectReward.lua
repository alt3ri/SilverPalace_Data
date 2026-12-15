local s_CSM_GDUI_DungeonSelectReward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDUI_DungeonSelectReward:OnConstruct(waitingList)
end

function s_CSM_GDUI_DungeonSelectReward:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DungeonsSelectRewardUI,
    AudioID = 0,
    WidgetName = "UMG_Dungeon_SelectReward_Popup"
  })
  self.RepeatableDungeonSystem = nil
end

function s_CSM_GDUI_DungeonSelectReward:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_GDUI_DungeonSelectReward:ClearData()
  self.ConfirmCallbackObject = nil
  self.ConfirmCallback = nil
  self.DungeonID = nil
  self.SelectDropID = nil
end

function s_CSM_GDUI_DungeonSelectReward:CloseThisWidget()
  self.ParentSubModule:CloseWidget("UMG_Dungeon_SelectReward_Popup")
  self:TryExitSystem()
  self:ClearData()
end

function s_CSM_GDUI_DungeonSelectReward:OnUnInitialize()
  self.HandleProxy = nil
  self:ClearData()
end

function s_CSM_GDUI_DungeonSelectReward:OnSystemFunctionActive(Params, WaitingList)
  if Params.ActiveParams and Params.ActiveParams.OpenDungeonsSelectRewardUI then
    self.DungeonID = Params.ActiveParams.OpenDungeonsSelectRewardUI.DungeonID
    self.SelectDropID = Params.ActiveParams.OpenDungeonsSelectRewardUI.SelectDropID
    self.ConfirmCallbackObject = Params.ActiveParams.OpenDungeonsSelectRewardUI.LuaObject
    self.ConfirmCallback = Params.ActiveParams.OpenDungeonsSelectRewardUI.ConfirmCallback
  else
    _SP.Logger.LogWarn("[DungeonSelectReward]s_CSM_GDUI_DungeonSelectReward:OnSystemFunctionActive OpenDungeonsSelectRewardUI is nil")
  end
  self.RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if not self.RepeatableDungeonSystem then
    _SP.Logger.LogWarn("[DungeonSelectReward]s_CSM_GDUI_DungeonSelectReward:OnSystemFunctionActive RepeatableDungeonSystem is nil !")
    return
  end
  local RewardDropList = {}
  local CutSelectDropIndex = 1
  local P_RepeatableDungeonsConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, self.DungeonID)
  if P_RepeatableDungeonsConfig then
    RewardDropList = P_RepeatableDungeonsConfig.RewardDrop
  else
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", self.DungeonID, nil, "s_CSM_GDUI_DungeonSelectReward: OnInitialize P_RepeatableDungeonsConfig is nil")
    return
  end
  self.ShowRewardList = {}
  for i = 1, #RewardDropList do
    if self.SelectDropID == RewardDropList[i] then
      CutSelectDropIndex = i
    end
    local RewardItems = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(RewardDropList[i])
    if RewardItems then
      local CutRewardList = {
        DropID = RewardDropList[i]
      }
      local RewardData = {}
      for _, RewardInfo in ipairs(RewardItems) do
        local RewardParams = _SP.SPUtil.split(RewardInfo, "=")
        RewardData[#RewardData + 1] = {
          ItemID = tonumber(RewardParams[1]),
          ItemCount = tonumber(RewardParams[2])
        }
      end
      CutRewardList.RewardDataList = RewardData
      self.ShowRewardList[#self.ShowRewardList + 1] = CutRewardList
    end
  end
  self.ViewModel:OpenWidget("UMG_Dungeon_SelectReward_Popup")
  local SelectRewardView = self.ViewModel:GetWidgetLuaObject("UMG_Dungeon_SelectReward_Popup")
  if not SelectRewardView then
    _SP.Logger.LogWarn("[DungeonSelectReward]s_CSM_GDUI_DungeonSelectReward:OnSystemFunctionActive SelectRewardView is nil !")
    return
  end
  SelectRewardView:UpdateRewardList(self.ShowRewardList, self.DungeonID, self.SelectDropID, CutSelectDropIndex)
end

function s_CSM_GDUI_DungeonSelectReward:ConfirmSelectedReward(DropID)
  self.RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if not self.RepeatableDungeonSystem then
    _SP.Logger.LogWarn("[DungeonSelectReward]s_CSM_GDUI_DungeonSelectReward:ConfirmSelectedReward RepeatableDungeonSystem is nil !")
    return
  end
  self.RepeatableDungeonSystem:SyncDungeonDrop(self.DungeonID, DropID or 0)
  if self.ConfirmCallback and self.ConfirmCallbackObject then
    self.ConfirmCallback(self.ConfirmCallbackObject, self.DungeonID)
  end
end

function s_CSM_GDUI_DungeonSelectReward:OnInitializeNetworkData(waitingList)
end

function s_CSM_GDUI_DungeonSelectReward:OnActive()
end

function s_CSM_GDUI_DungeonSelectReward:OnClear(waitingList)
end

return s_CSM_GDUI_DungeonSelectReward
