local c_UMG_Dungeon_Task = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_Task:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TaskIconSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TaskDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vertical_StarRequirement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_1_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_2_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_3_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Size_Title_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vertical_StarRequirement_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Txt_Title_Text = ""
  self.WidgetBinding.StarRequirement_1_Txt_Requirement_Text = ""
  self.WidgetBinding.StarRequirement_2_Txt_Requirement_Text = ""
  self.WidgetBinding.StarRequirement_3_Txt_Requirement_Text = ""
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  self.DungeonUIDispatcherModule = self:GetOtherSubModule("DungeonUIDispatcher")
  if self.DungeonUIDispatcherModule then
    self.DungeonUIDispatcherModule:RegisterEvent(self.DungeonUIDispatcherModule.EventEnum.SetDungeonTargetTextParam, self, self.UpdateTaskStateFightDesc)
    self.DungeonUIDispatcherModule:RegisterEvent(self.DungeonUIDispatcherModule.EventEnum.ResetTargetUI, self, self.ResetTargetUI)
    self.OnAbyssTargetFailedHandle = self.DungeonUIDispatcherModule:RegisterAbyssTargetFailed(self, self.InitAbyssInfo)
  end
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if self.RepeatableDungeonSystemModule then
    self.OnDungeonBattleStartHandle = self.RepeatableDungeonSystemModule:RegisterDungeonBattleStart(self, self.SetTaskStateFight)
  end
  self.CurIconName = nil
  self.CurTraceInfoArgs = nil
  self:InitTraceInfoController()
end

function c_UMG_Dungeon_Task:OnUnInitialize()
  if self.RepeatableDungeonSystemModule and self.OnDungeonBattleStartHandle then
    self.RepeatableDungeonSystemModule:UnregisterDungeonBattleStart(self.OnDungeonBattleStartHandle)
    self.OnDungeonBattleStartHandle = nil
  end
  if self.DungeonUIDispatcherModule then
    self.DungeonUIDispatcherModule:UnRegisterEvent(self.DungeonUIDispatcherModule.EventEnum.SetDungeonTargetTextParam)
    self.DungeonUIDispatcherModule:UnRegisterEvent(self.DungeonUIDispatcherModule.EventEnum.ResetTargetUI)
    self.DungeonUIDispatcherModule:UnRegisterAbyssTargetFailed(self.OnAbyssTargetFailedHandle)
  end
  self:UnInitTraceInfoController()
  if self.DungeonUIDispatcher then
    self.DungeonUIDispatcher:UnRegisterEvent(self.DungeonUIDispatcher.EventEnum.ResetTargetUI)
  end
end

function c_UMG_Dungeon_Task:OnShow()
  self:RefreshTaskUIState()
end

function c_UMG_Dungeon_Task:RefreshTaskUIState()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if WorldState == UE.EWorldState.EWS_Fight then
    self:SetTaskStateFight()
  elseif self.RepeatableDungeonSystemModule and self.RepeatableDungeonSystemModule:IsDungeonBattleFinish() then
    self:SetTaskStateCompleted()
  else
    self:SetTaskStateDefault()
  end
  if self.DungeonModule and self.DungeonModule:IsAbyssType() then
    self.WidgetBinding.Size_Title_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Vertical_StarRequirement_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:InitAbyssInfo()
  else
    self.WidgetBinding.Size_Title_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Vertical_StarRequirement_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Dungeon_Task:OnHidden()
end

function c_UMG_Dungeon_Task:GetCurDungeonTaskUI_IconActiveWidgetIndex()
  return self.WidgetBinding.TaskIconSwitcher_ActiveWidgetIndex
end

function c_UMG_Dungeon_Task:InitAbyssInfo()
  local TargetInfoList = self.DungeonUIDispatcherModule:GetCurAbyssTargetInfoList()
  for index, TargetInfo in pairs(TargetInfoList) do
    self:SetWidgetLuaBindingLocalizedText("StarRequirement_" .. index .. "_Txt_Requirement_Text", TargetInfo.Desc)
    local Widget = self.WidgetBP["StarRequirement_" .. tostring(index)]
    if Widget then
      if TargetInfo.bFailed then
        Widget:SetRenderOpacity(0.5)
        Widget.Star_State:WBPSetLight(false)
      else
        Widget:SetRenderOpacity(1)
        Widget.Star_State:WBPSetLight(true)
      end
    end
  end
  local AbyssInfo = self.DungeonUIDispatcherModule:GetCurAbyssInfo()
  local AbyssID = AbyssInfo.AbyssID
  local LayerIndex = AbyssInfo.LayerIndex
  local AbyssName = -1
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AbyssTable, AbyssID)
  if Config and Config.AbyssName then
    AbyssName = Config.AbyssName
  else
    _SP.Logger.LogCfgError("C_AbyssTable", AbyssID, "AbyssName", "c_UMG_Dungeon_Task:InitAbyssInfo AbyssName is nil, AbyssID=%s", tostring(AbyssID))
  end
  local RoomInfo = self.DungeonUIDispatcherModule:GetCurAbyssRoomInfo()
  local RoomIndex = RoomInfo.RoomIndex
  local MaxRoomIndex = RoomInfo.MaxRoomIndex
  if 1 == RoomIndex and RoomIndex == MaxRoomIndex then
    self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1880000170, _SP.LocalizeUtil.LocalizeMark(0), AbyssName, LayerIndex)
    return
  end
  local CurStageTransId = 1880000133
  if 1 == RoomIndex then
    CurStageTransId = 1880000133
  elseif RoomIndex == MaxRoomIndex then
    CurStageTransId = 1880000135
  else
    CurStageTransId = 1880000134
  end
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1880000132, _SP.LocalizeUtil.LocalizeMark(0, 2), AbyssName, LayerIndex, CurStageTransId)
end

function c_UMG_Dungeon_Task:SetTaskStateDefault()
  if not self.TraceInfoController then
    return
  end
  self.TraceInfoController:SetIconName("Normal")
  self.CurIconName = "Normal"
  if self.RepeatableDungeonSystemModule then
    local DungeonData = self.RepeatableDungeonSystemModule:GetDungeonData(self.RepeatableDungeonSystemModule:GetCurrentDungeonID())
    if DungeonData and DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldLevelBoss then
      self.TraceInfoController:SetTextByTransID(1010600091)
      self.CurTraceInfoArgs = {1010600091}
      return
    elseif DungeonData and DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.CharacterTrial then
      self.TraceInfoController:SetTextByTransID(1030000441)
      self.CurTraceInfoArgs = {1030000441}
      return
    end
  end
  if self.DungeonModule then
    local CharacterTrialInfo = self.DungeonModule:GetCurrentCharacterTrialInfo()
    if CharacterTrialInfo then
      self.TraceInfoController:SetIconName("TutorialTask")
      self.CurIconName = "TutorialTask"
    end
  end
  self.CurTraceInfoArgs = {1010600049}
  self.TraceInfoController:SetTextByTransID(1010600049)
end

function c_UMG_Dungeon_Task:SetTaskStateFight()
  if self.TraceInfoController then
    self.CurIconName = "Fight"
    self.TraceInfoController:SetIconName("Fight")
  end
  self:UpdateTaskStateFightDesc()
end

function c_UMG_Dungeon_Task:SetTaskStateCompleted()
  if self.TraceInfoController then
    self.CurIconName = "Finish"
    self.TraceInfoController:SetIconName("Finish")
    self.CurTraceInfoArgs = {1010600050}
    self.TraceInfoController:SetTextByTransID(1010600050)
  end
end

function c_UMG_Dungeon_Task:UpdateTaskStateFightDesc()
  if not self.RepeatableDungeonSystemModule then
    return
  end
  if self.DungeonUIDispatcherModule and self.DungeonUIDispatcherModule:IsCharacterTutorialUIMode() then
    return
  end
  local CurKilledMonsterNum = 0
  local TotalMonsterNum = 0
  local BattleID = self.RepeatableDungeonSystemModule:GetDungeonBattleID()
  CurKilledMonsterNum, TotalMonsterNum = self.DungeonUIDispatcherModule:GetCurBattleMonsterNum()
  local C_DungeonsBattleTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable, BattleID)
  local DescID = 1010600051
  if C_DungeonsBattleTabInfo and C_DungeonsBattleTabInfo.BattleTarget then
    DescID = C_DungeonsBattleTabInfo.BattleTarget
  end
  if CurKilledMonsterNum > 0 and CurKilledMonsterNum == TotalMonsterNum then
    self:SetTaskStateCompleted()
  elseif self.TraceInfoController then
    self.CurTraceInfoArgs = {
      DescID,
      nil,
      CurKilledMonsterNum,
      TotalMonsterNum
    }
    self.TraceInfoController:SetTextByTransID(DescID, nil, CurKilledMonsterNum, TotalMonsterNum)
  end
end

function c_UMG_Dungeon_Task:InitTraceInfoController()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.TraceInfoController = PlatformUIModule:GetWidgetController("UMG_HUDCommon_TraceInfo_New", self.WidgetBP.TraceInfo_New)
  end
end

function c_UMG_Dungeon_Task:UnInitTraceInfoController()
  if self.TraceInfoController then
    self.TraceInfoController:Release()
    self.TraceInfoController = nil
  end
end

function c_UMG_Dungeon_Task:ResetTargetUI()
  self:RefreshTaskUIState()
end

return c_UMG_Dungeon_Task
