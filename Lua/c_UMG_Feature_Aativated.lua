local c_UMG_Feature_Aativated = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Feature_Aativated:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Open_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_SkipText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichText_OperateText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Open_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BottomPopupSystem = self:GetSubModuleSystem("BottomPopup")
  self:SetWidgetLuaBindingLocalizedText("Txt_Open_Text", 1019900106)
  self:SetWidgetLuaBindingLocalizedText("SPRichText_OperateText_Text", 1970000032)
  self:SetWidgetLuaBindingValue("Overlay_SkipText_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.Info = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Feature_Aativated:OnUnInitialize()
  self.Info = {}
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Feature_Aativated:OnShow()
end

function c_UMG_Feature_Aativated:OnHidden()
end

function c_UMG_Feature_Aativated:SetProgressTimePercent(Percent)
  if type(Percent) ~= "number" then
    _SP.Logger.LogWarn(string.format("c_UMG_Feature_Aativated:SetProgressTimePercent Percent invalid %s", tostring(Percent)))
    return
  end
  local ProgressBar = self.WidgetBP and self.WidgetBP.Progress_Time or nil
  if not ProgressBar then
    if not self.bLoggedMissingProgressTime then
      self.bLoggedMissingProgressTime = true
      _SP.Logger.Log(string.format("[DEBUG-LOG] UMG_Feature_Aativated Progress_Time nil ControllerID=%s", tostring(self.ControllerID)))
    end
    return
  end
  ProgressBar:SetPercent(Percent)
end

function c_UMG_Feature_Aativated:OnLoadData(TipInfo)
  if not TipInfo then
    _SP.Logger.LogWarn("c_UMG_Feature_Aativated:OnLoadData Info is nil")
    return
  end
  if not TipInfo.Data then
    _SP.Logger.LogWarn("c_UMG_Feature_Aativated:OnLoadData Data is nil")
    return
  end
  local FeatureID = TipInfo.Data.FeatureID
  self.Info = TipInfo
  if type(FeatureID) ~= "number" then
    _SP.Logger.LogWarn("c_UMG_Feature_Aativated:OnLoadData FeatureID not number")
    return
  end
  local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, FeatureID)
  if FeatureInfo then
    self:SetWidgetLuaBindingLocalizedText("Txt_Name_Text", FeatureInfo.FeatureName)
    self:SetWidgetLuaBindingValue("Img_Icon_Visibility", UE.ESlateVisibility.Hidden)
    self:SetWidgetLuaBindingLocalizedText("Txt_Open_Text", FeatureInfo.LevelBTitle)
    self:SetWidgetLuaBindingValue("Txt_Open_Visibility", FeatureInfo.LevelBTitle and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Overlay_SkipText_Visibility", FeatureInfo.JumpID and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self.IconLoader:LoadIcon(FeatureInfo.FinishIcon, self, self.OnLoadIcon)
  else
    _SP.Logger.LogCfgError("P_UnlockFeatureTable", FeatureID, nil, "c_UMG_Feature_Aativated:OnLoadData FeatureInfo Error FeatureID:%s", tostring(FeatureID))
  end
  if self.BottomPopupSystem then
    self.BottomPopupSystem:OnLoadDataFinished()
  end
end

function c_UMG_Feature_Aativated:OnLoadIcon(ImageTexture)
  if not ImageTexture then
    return
  end
  if self.WidgetBP.Img_Icon then
    self.WidgetBP.Img_Icon:SetBrushFromTexture(ImageTexture)
  end
  self:SetWidgetLuaBindingValue("Img_Icon_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Feature_Aativated:BindEvent_Btn_Tips_OnClicked()
  self:SkipToSystem()
end

function c_UMG_Feature_Aativated:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H then
    self:SkipToSystem()
    return true
  end
  return false
end

function c_UMG_Feature_Aativated:SkipToSystem()
  local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, self.Info.Data.FeatureID)
  if not FeatureInfo then
    return
  end
  local JumpID = FeatureInfo.JumpID
  if JumpID then
    _SP.SystemFunctionController:ExecuteSystemJump(JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
    if self.BottomPopupSystem then
      self.BottomPopupSystem:TryCloseWidget(self.ControllerID)
    end
  else
    _SP.Logger.LogWarn("c_UMG_Feature_Aativated:SkipToSystem JumpID is nil")
  end
end

return c_UMG_Feature_Aativated
