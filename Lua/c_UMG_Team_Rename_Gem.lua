local c_UMG_Team_Rename_Gem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_Rename_Gem:OnInitialize()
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
    HandleKey_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_Cancel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_OK_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.GemUISystem
  self.TeamID = nil
  self.TeamName = ""
  self.TeamMaxNum = self.ParentSubModule.SubModuleConfig.TeamMaxNum
end

function c_UMG_Team_Rename_Gem:OnUnInitialize()
end

function c_UMG_Team_Rename_Gem:OnShow()
  self:InitTrans()
  self:SetWidgetLuaBindingValue("TeamRename_Num", "0/" .. self.TeamMaxNum)
  self:SetWidgetLuaBindingValue("TeamRename_TipsVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Team_Rename_Gem:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Title", 1010800011)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Des", 1010800012)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Hint", 1010800013)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_OK", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Cancel", 1700000030)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Tips", 1011200007)
  self:SetWidgetLuaBindingLocalizedText("HandleKey_Name_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("HandleKey_Cancel_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("HandleKey_OK_Text", 1000001001)
end

function c_UMG_Team_Rename_Gem:OnHidden()
  self.TeamID = nil
  self.TeamName = ""
  self:SetWidgetLuaBindingValue("TeamRename_Name", self.TeamName)
end

function c_UMG_Team_Rename_Gem:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if false == bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
    self:OnGamepadAKey()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    self:OnGamepadViewKey()
    return true
  end
  return false
end

function c_UMG_Team_Rename_Gem:SetSelfTeamID(TeamID)
  self.TeamID = TeamID
end

function c_UMG_Team_Rename_Gem:Btn_Close_OnButtonClicked()
  self:CloseWidget()
end

function c_UMG_Team_Rename_Gem:Btn_OK_OnButtonClicked()
  self.TeamUISystem:SetTeamName(self.TeamName, self.TeamID)
  self:CloseWidget()
end

function c_UMG_Team_Rename_Gem:Btn_Cancel_OnButtonClicked()
  self:CloseWidget()
end

function c_UMG_Team_Rename_Gem:CloseWidget()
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

function c_UMG_Team_Rename_Gem:Text_Name_OnTextChanged(newText)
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

function c_UMG_Team_Rename_Gem:Text_Name_OnTextCommitted(newText)
end

function c_UMG_Team_Rename_Gem:OnGamepadAKey()
  self:Btn_OK_OnButtonClicked()
end

function c_UMG_Team_Rename_Gem:OnGamepadViewKey()
  self.WidgetBP.Text_Name:SetFocus()
end

return c_UMG_Team_Rename_Gem
