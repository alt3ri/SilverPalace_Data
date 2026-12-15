local c_UMG_Team_Rename = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_Rename:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamRename_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Des = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Hint = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Cancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_OK = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Num = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Tips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_TipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi1 = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:BindingKey2TargetKey()
  self:SetWidgetLuaBindingValue("GamepadVisi", UE.ESlateVisibility.Collapsed)
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.TeamID = nil
  self.TeamName = ""
  self.TeamMaxNum = self.ParentSubModule.SubModuleConfig.TeamMaxNum
end

function c_UMG_Team_Rename:BindingKey2TargetKey()
  self.ViewModel:BindWidgetLuaBindingKeyToTargetKey(self.ControllerID, "GamepadVisi1", "GamepadVisi")
  self.ViewModel:BindWidgetLuaBindingKeyToTargetKey(self.ControllerID, "GamepadVisi2", "GamepadVisi")
end

function c_UMG_Team_Rename:OnUnInitialize()
end

function c_UMG_Team_Rename:OnShow()
  self:InitTrans()
  self:SetWidgetLuaBindingValue("TeamRename_Num", "0/" .. self.TeamMaxNum)
  self:SetWidgetLuaBindingValue("TeamRename_TipsVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Team_Rename:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Title", 1010800011)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Des", 1010800012)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Hint", 1010800013)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_OK", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Cancel", 1700000030)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Tips", 1011200007)
end

function c_UMG_Team_Rename:OnHidden()
  self.TeamID = nil
  self.TeamName = ""
  self:SetWidgetLuaBindingValue("TeamRename_Name", self.TeamName)
end

function c_UMG_Team_Rename:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if false == bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
    self:OnGamepadAKey()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:OnGamepadBKey()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    self:OnGamepadViewKey()
    return true
  end
  return false
end

function c_UMG_Team_Rename:SetSelfTeamID(TeamID)
  self.TeamID = TeamID
end

function c_UMG_Team_Rename:OnExitKeyExecute()
  self.bExitFromKey = true
  self:Btn_Close_OnButtonClicked()
  return true
end

function c_UMG_Team_Rename:Btn_Close_OnButtonClicked()
  self:CloseWidget()
end

function c_UMG_Team_Rename:Btn_OK_OnButtonClicked()
  self.TeamUISystem:SetTeamName(self.TeamName, self.TeamID)
  self:CloseWidget()
end

function c_UMG_Team_Rename:Btn_Cancel_OnButtonClicked()
  self:CloseWidget()
end

function c_UMG_Team_Rename:CloseWidget()
  self.ViewModel:CloseWidget(self.WidgetName)
end

local function getByteSize(str)
  local size = 0
  local i = 1
  while i <= #str do
    local byte = string.byte(str, i)
    if byte >= 128 then
      size = size + 2
      i = i + 3
    else
      size = size + 1
      i = i + 1
    end
  end
  return size
end

function c_UMG_Team_Rename:Text_Name_OnTextChanged(newText)
  local Len = getByteSize(newText)
  self:SetWidgetLuaBindingValue("TeamRename_Name", newText)
  local LenStr = ""
  if Len > self.TeamMaxNum then
    LenStr = table.concat({
      "<S_Warn22>",
      Len,
      "</>/",
      self.TeamMaxNum
    })
    self:SetWidgetLuaBindingValue("TeamRename_TipsVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Btn_OK:SetIsEnabled(false)
    self.TeamName = ""
  else
    LenStr = table.concat({
      Len,
      "/",
      self.TeamMaxNum
    })
    self:SetWidgetLuaBindingValue("TeamRename_TipsVisi", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_OK:SetIsEnabled(true)
    self.TeamName = newText
  end
  self:SetWidgetLuaBindingValue("TeamRename_Num", LenStr)
end

function c_UMG_Team_Rename:Text_Name_OnTextCommitted(newText)
end

function c_UMG_Team_Rename:OnGamepadAKey()
  self:Btn_OK_OnButtonClicked()
end

function c_UMG_Team_Rename:OnGamepadBKey()
  self:Btn_Cancel_OnButtonClicked()
end

function c_UMG_Team_Rename:OnGamepadViewKey()
  self.WidgetBP.Text_Name:SetFocus()
end

return c_UMG_Team_Rename
