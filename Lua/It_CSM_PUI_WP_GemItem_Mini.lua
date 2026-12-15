local It_CSM_PUI_WP_GemItem_Mini = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_WP_GemItem_Mini:OnConstruct_Extend(GemID, GemLevel)
  self.GemID = GemID
  self.GemLevel = GemLevel or 1
  if self.WidgetBP.Btn_ViewDetails and self.WidgetBP.Btn_ViewDetails.Btn_ClickArea then
    self.OnButtonClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_ViewDetails.Btn_ClickArea.OnClicked, self, self.OnDetailButtonClicked)
  end
  if self.WidgetBP.Button_View then
    self.OnButtonViewClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_View.OnClicked, self, self.OnDetailButtonClicked)
  end
  self:InitView()
  self:SetShowDetail(false)
end

function It_CSM_PUI_WP_GemItem_Mini:OnDestruct_Extend()
  if self.OnButtonClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnButtonClickedHandle)
    self.OnButtonClickedHandle = nil
  end
  if self.OnButtonViewClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnButtonViewClickedHandle)
    self.OnButtonViewClickedHandle = nil
  end
end

function It_CSM_PUI_WP_GemItem_Mini:InitView()
  local GemDataConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, self.GemID)
  if not GemDataConfig then
    _SP.Logger.LogWarn("It_CSM_PUI_WP_GemItem_Mini:InitView() - Could not find GemID %s in P_WPGem", tostring(self.GemID))
    return
  end
  if self.WidgetBP.Text_Name and self.WidgetBP.Text_Level then
    self.WidgetBP.Text_Name:SetText(self:GetTextUseID(GemDataConfig.GemName))
    self.WidgetBP.Text_Level:SetText(self:GetTextUseID(1910000191, self.GemLevel))
  end
  if GemDataConfig.GemIcon then
    self:LoadIcon(GemDataConfig.GemIcon, self, self.OnLoadedIcon, self.WidgetBP.Img_Activator)
  end
end

function It_CSM_PUI_WP_GemItem_Mini:SetShowDetail(bShowDetail)
  if bShowDetail then
    if self.WidgetBP.Btn_ViewDetails then
      self.WidgetBP.Btn_ViewDetails:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    end
    if self.WidgetBP.Button_View then
      self.WidgetBP.Button_View:SetVisibility(UE.ESlateVisibility.Visible)
    end
    if self.WidgetBP.UMG_InputPrompt then
      self.WidgetBP.UMG_InputPrompt:WBPSetText("<img id=\"Gamepad_Special_Left\"/>")
    end
  else
    if self.WidgetBP.Btn_ViewDetails then
      self.WidgetBP.Btn_ViewDetails:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.WidgetBP.Button_View then
      self.WidgetBP.Button_View:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.WidgetBP.UMG_InputPrompt then
      self.WidgetBP.UMG_InputPrompt:WBPSetText("")
    end
  end
end

function It_CSM_PUI_WP_GemItem_Mini:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function It_CSM_PUI_WP_GemItem_Mini:OnDetailButtonClicked()
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Gem", {
    self.GemID,
    self.GemLevel
  }, false)
end

return It_CSM_PUI_WP_GemItem_Mini
