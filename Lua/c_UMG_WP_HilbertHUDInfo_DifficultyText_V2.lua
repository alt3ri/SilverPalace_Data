local c_UMG_WP_HilbertHUDInfo_DifficultyText_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertHUDInfo_DifficultyText_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Difficulty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Text_Difficulty_Text = ""
  if self.ParentSubModule == self:GetOtherSubModule("WantedPosterHUD") then
    self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
    if self.CommonUISubModule then
      self.HUDHandle = self.CommonUISubModule:AddWidgetToHUD(self.WidgetBP, "A2_TaskTop", UE.EHorizontalAlignment.HAlign_Left, UE.EVerticalAlignment.VAlign_Top)
    end
  end
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  self:InitView()
end

function c_UMG_WP_HilbertHUDInfo_DifficultyText_V2:OnUnInitialize()
  if self.HUDHandle then
    self.CommonUISubModule:RemoveWidgetFromHUDByHandle(self.HUDHandle)
    self.HUDHandle = nil
  end
end

function c_UMG_WP_HilbertHUDInfo_DifficultyText_V2:OnShow()
end

function c_UMG_WP_HilbertHUDInfo_DifficultyText_V2:OnHidden()
end

function c_UMG_WP_HilbertHUDInfo_DifficultyText_V2:InitView()
  local RoomTransID = -1
  local Difficulty = 1
  local RoomID = 101
  self.WantedPosterID = self.WantedPosterGameplayModule:GetWPEntryID()
  local WantedPosterEntryTable_Config = self.WantedPosterGameplayModule:GetWPEntryCfgData()
  if WantedPosterEntryTable_Config then
    Difficulty = _SP.LocalizeUtil.GetRomaNumberText(WantedPosterEntryTable_Config.Difficulty)
    RoomID = WantedPosterEntryTable_Config.WantedPosterID
  end
  local P_WantedPosterTable_Config = self.WantedPosterGameplayModule:GetWantedPosterCfgData()
  if P_WantedPosterTable_Config then
    RoomTransID = P_WantedPosterTable_Config.Name
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Difficulty_Text", 1910000306, _SP.LocalizeUtil.LocalizeMark(0), RoomTransID, Difficulty)
end

return c_UMG_WP_HilbertHUDInfo_DifficultyText_V2
