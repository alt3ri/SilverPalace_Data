local c_UMG_ConfirmAndPauseUI_LevelInfoEntry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_LevelInfoEntry:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BuffDescList = {}
end

function c_UMG_ConfirmAndPauseUI_LevelInfoEntry:ApplyTitleText()
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local TextID = Config and Config.LevelInfoTitleTextID
  if type(TextID) ~= "number" or TextID <= 0 then
    _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_LevelInfoEntry:ApplyTitleText text id nil")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", TextID)
  local Title = self.WidgetBP and self.WidgetBP.Text_Title
  if Title and Title.SetText and _SP.MultiLanguageManager then
    Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TextID) or "")
  end
end

function c_UMG_ConfirmAndPauseUI_LevelInfoEntry:OnShow()
  local PauseSystem = self:GetSubModuleSystem("ConfirmAndPauseUI")
  if nil == PauseSystem or nil == PauseSystem.CollectLevelInfoBuffDescList then
    _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_LevelInfoEntry:OnShow pause system nil")
    self:ApplyTitleText()
    return
  end
  self.BuffDescList = PauseSystem:CollectLevelInfoBuffDescList() or {}
  if 0 == #self.BuffDescList then
    if self.WidgetBP and self.WidgetBP.SetVisibility then
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    _SP.Logger.LogFormat("[DEBUG-LOG] pause level info hidden widget=UMG_ConfirmAndPauseUI_LevelInfoEntry buff=0")
    return
  end
  if self.WidgetBP and self.WidgetBP.SetVisibility then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:ApplyTitleText()
  if self.WidgetBP and self.WidgetBP.UniFallView_Item then
    self.WidgetBP.UniFallView_Item:BP_SetListItems(#self.BuffDescList)
  else
    _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_LevelInfoEntry:OnShow UniFallView_Item nil")
  end
end

function c_UMG_ConfirmAndPauseUI_LevelInfoEntry:OnHidden()
end

function c_UMG_ConfirmAndPauseUI_LevelInfoEntry:OnUnInitialize()
  self.BuffDescList = nil
end

function c_UMG_ConfirmAndPauseUI_LevelInfoEntry:BindEvent_UniFallView_Item_BP_OnEntryInitialized(Index, Widget)
  if not Widget or not Widget.Text_Content then
    _SP.Logger.LogWarn(string.format("c_UMG_ConfirmAndPauseUI_LevelInfoEntry:BindEvent_UniFallView_Item_BP_OnEntryInitialized Text_Content nil, Index:%s", tostring(Index)))
    return
  end
  if not self.BuffDescList then
    return
  end
  local DescID = self.BuffDescList[Index + 1]
  if not DescID then
    return
  end
  Widget.Text_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(DescID) or "")
end

function c_UMG_ConfirmAndPauseUI_LevelInfoEntry:BindEvent_UniFallView_Item_BP_OnEntryReleased(Index, Widget)
end

function c_UMG_ConfirmAndPauseUI_LevelInfoEntry:BindEvent_UniFallView_Item_BP_OnListInitFinished()
end

return c_UMG_ConfirmAndPauseUI_LevelInfoEntry
