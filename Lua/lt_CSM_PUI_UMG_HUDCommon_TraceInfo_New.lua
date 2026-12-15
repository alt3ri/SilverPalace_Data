local lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New:OnConstruct_Extend(IconName)
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self:SetIconName(IconName)
end

function lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New:OnDestruct_Extend()
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
    self.OnLanguageChangedHandle = nil
  end
end

function lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New:SetIconName(IconName)
  if not self.WidgetBP.Icon then
    return
  end
  if IconName then
    self.WidgetBP.Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local IconPath
    local C_TraceInfoIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TraceInfoIconTable)
    if C_TraceInfoIconTable then
      for _, Config in pairs(C_TraceInfoIconTable) do
        if Config.Key and Config.Value and Config.Key == IconName then
          IconPath = Config.Value
        end
      end
    end
    if IconPath then
      self:LoadIcon(IconPath, self, self.OnIconLoaded)
    end
  else
    self.WidgetBP.Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New:SetText(Text)
  if not self.WidgetBP.SPRichTextBlock_Tip then
    return
  end
  Text = Text or ""
  Text = _SP.RichTextUtil.TryRichTextConversation(Text)
  self.WidgetBP.SPRichTextBlock_Tip:SetText(Text)
end

function lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New:SetTextByTransID(...)
  self.TextTransArgs = {
    ...
  }
  self:UpdateTextByTransArgs()
end

function lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New:PlayAnimation(AnimationName, ...)
  if self.WidgetBP[AnimationName] then
    self.WidgetBP:PlayAnimation(self.WidgetBP[AnimationName], ...)
  end
end

function lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New:OnIconLoaded(Texture)
  if Texture and self.WidgetBP.Img_Icon then
    self.WidgetBP.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New:UpdateTextByTransArgs()
  if not self.TextTransArgs or not self.WidgetBP.SPRichTextBlock_Tip then
    return
  end
  local LocalizedText = _SP.MultiLanguageManager:TryGetLocalizedText(table.unpack(self.TextTransArgs))
  local ConvertedRichText = _SP.RichTextUtil.TryRichTextConversation(LocalizedText)
  self.WidgetBP.SPRichTextBlock_Tip:SetText(ConvertedRichText)
end

function lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New:OnLanguageChanged()
  self:UpdateTextByTransArgs()
end

return lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New
