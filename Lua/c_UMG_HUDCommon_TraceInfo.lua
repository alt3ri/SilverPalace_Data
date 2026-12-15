local c_UMG_HUDCommon_TraceInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HUDCommon_TraceInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    SPRichTextBlock_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Icon_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.SPRichTextBlock_Tip_Text = ""
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.IconNameMap = {}
  local C_TraceInfoIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TraceInfoIconTable)
  if C_TraceInfoIconTable then
    for _, Config in pairs(C_TraceInfoIconTable) do
      if Config.Key and Config.Value then
        self.IconNameMap[Config.Key] = Config.Value
      end
    end
  end
end

function c_UMG_HUDCommon_TraceInfo:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_HUDCommon_TraceInfo:OnShow()
end

function c_UMG_HUDCommon_TraceInfo:OnHidden()
end

function c_UMG_HUDCommon_TraceInfo:SetIconName(IconName)
  if not IconName then
    self.WidgetBinding.Icon_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  local IconPath = self.IconNameMap[IconName]
  if not IconPath then
    self.WidgetBinding.Icon_Visibility = UE.ESlateVisibility.Collapsed
    _SP.Logger.LogWarn("C_TraceInfoIconTable could not find Key %s", tostring(IconName))
    return
  end
  if self.IconLoader then
    self.WidgetBinding.Icon_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadedIcon)
  end
end

function c_UMG_HUDCommon_TraceInfo:OnLoadedIcon(Texture)
  if Texture then
    self.WidgetBinding.Img_Icon_SetBrushFromTexture = Texture
  end
end

function c_UMG_HUDCommon_TraceInfo:SetTraceInfoText(...)
  self:SetWidgetLuaBindingLocalizedText("SPRichTextBlock_Tip_Text", ...)
end

return c_UMG_HUDCommon_TraceInfo
