local c_UMG_RegionalReward_ProgressFeedback = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RegionalReward_ProgressFeedback:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressItem_3_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ProgressItem_2_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ProgressItem_1_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Discover_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
  self.Info = {}
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Text_InputPrompt_Text", 1831100002)
  self:SetWidgetLuaBindingValue("InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.InputPrompt.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RegionalReward_ProgressFeedback:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.WidgetBP.InputPrompt.UMG_InputPrompt:WBPSetText("<img id=\"Gamepad_FaceButton_Right\"/>")
    self.WidgetBP.InputPrompt.UMG_InputPrompt.Panel_Progress:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.InputPrompt.UMG_InputPrompt.Txt_Key:SetText("<img id=\"H\"/>")
    self.WidgetBP.InputPrompt.UMG_InputPrompt.Panel_Progress:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RegionalReward_ProgressFeedback:OnUnInitialize()
  self.Info = nil
  self.GetPreciousItemTipSystem = nil
  self.MonsterHuntModule = nil
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_RegionalReward_ProgressFeedback:OnShow()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  local HuntID = self.Info.HuntID
  local NodeID = self.Info.NodeID
  local HuntTarget = self.MonsterHuntModule:GetHuntObject(HuntID)
  if not HuntTarget then
    _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback OnShow() HuntTarget is nil")
    return
  end
  local current_index, count, completed_percent, stage_id = HuntTarget:GetStageProgress()
  local targetPrecent = self:GetTargetPrecent(stage_id)
  _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback OnShow() current_index: " .. current_index .. ", count: " .. count .. ", completed_percent: " .. completed_percent .. ", stage_id: " .. stage_id .. ", targetPrecent: " .. targetPrecent)
  local node_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
  local Desc = node_cfg and node_cfg.DetailDescID or 0
  self:SetWidgetLuaBindingLocalizedText("Text_Description_Text", Desc)
  local IsCompleted = completed_percent >= targetPrecent
  if IsCompleted then
    if current_index == count then
      self:SetWidgetLuaBindingLocalizedText("Text_Discover_Text", 1831100027)
    else
      self:SetWidgetLuaBindingLocalizedText("Text_Discover_Text", 1831100011)
    end
  else
    self:SetWidgetLuaBindingLocalizedText("Text_Discover_Text", 1831100010)
  end
  local CurProgress = IsCompleted and current_index or current_index - 1
  local MaxProgress = math.min(3, count - 1)
  for i = 1, MaxProgress do
    self:SetWidgetLuaBindingValue("ProgressItem_" .. i .. "_SW_State_ActiveWidgetIndex", i <= CurProgress and 1 or 0)
  end
  local ProgressText = table.concat({
    math.min(CurProgress, MaxProgress),
    MaxProgress
  }, "/")
  self:SetWidgetLuaBindingValue("Text_Progress_Text", ProgressText)
  self.ParentSubModule:DisableHudSFT(self.WidgetName)
end

function c_UMG_RegionalReward_ProgressFeedback:OnHidden()
  self.ParentSubModule:ResetHudSFT(self.WidgetName)
end

function c_UMG_RegionalReward_ProgressFeedback:OnInterfaceDetail()
  self:BindEvent_Btn_Click_OnClicked()
end

function c_UMG_RegionalReward_ProgressFeedback:BindEvent_Btn_Click_OnClicked()
  local MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  if not MonsterHuntModule then
    _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup: MonsterHuntModule is nil")
    return
  end
  local HuntSource = MonsterHuntModule.OpenDetectiveHandbookSource
  MonsterHuntModule:OpenDetectiveHandbook(HuntSource.AcceptNotice)
end

function c_UMG_RegionalReward_ProgressFeedback:OnLoadData(TipInfo)
  self.Info = TipInfo
  self.GetPreciousItemTipSystem:OnLoadDataFinished()
end

function c_UMG_RegionalReward_ProgressFeedback:GetTargetPrecent(stage_id)
  local stage_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, stage_id)
  if not stage_cfg then
    _SP.Logger.LogCfgError("P_HuntStageTable", stage_id, nil, "[HuntTarget] IsStageCompleted - \232\142\183\229\143\150\233\152\182\230\174\181\233\133\141\231\189\174\229\164\177\232\180\165, stage_id=%s", tostring(stage_id))
    return 100
  end
  return stage_cfg.Percent
end

function c_UMG_RegionalReward_ProgressFeedback:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H then
    self:OnInterfaceDetail()
    return true
  end
  return false
end

return c_UMG_RegionalReward_ProgressFeedback
