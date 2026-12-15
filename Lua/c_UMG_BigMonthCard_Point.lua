local c_UMG_BigMonthCard_Point = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_BigMonthCard_Point:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Dark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self:GetSubModuleSystem("System")
end

function c_UMG_BigMonthCard_Point:OnUnInitialize()
  self:UnRegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Point:OnShow()
end

function c_UMG_BigMonthCard_Point:OnHidden()
end

function c_UMG_BigMonthCard_Point:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
  self:RegisterDelegateEvents()
  self:_UpdatePointSelectedShow(EntryIndex + 1)
end

function c_UMG_BigMonthCard_Point:OnEntryWidgetReleased(EntryIndex, EntryWidget)
  self:UnRegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Point:OnCarouselMotiveFinished(...)
  self:_UpdatePointSelectedShow()
end

function c_UMG_BigMonthCard_Point:_UpdatePointSelectedShow(PointIndex)
  if not PointIndex and self.EntryWidgetIndex then
    PointIndex = self.EntryWidgetIndex + 1
  end
  if not PointIndex then
    return
  end
  local LightVis, CurrCarouselMotiveIndex = UE.ESlateVisibility.Collapsed
  if self.UISystem then
    CurrCarouselMotiveIndex = self.UISystem:GetCurrCarouselMotiveIndex()
    LightVis = PointIndex == CurrCarouselMotiveIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  end
  self.WidgetBP.Img_Light:SetVisibility(LightVis)
  local PointListController = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard_PointList")
  if PointListController and CurrCarouselMotiveIndex == PointIndex then
    PointListController.WidgetBP.UniFallView_Point:BP_SetSelectedItem(PointIndex - 1)
  end
end

function c_UMG_BigMonthCard_Point:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  if self.UISystem and not self.OnCarouselMotiveFinishedDeleID then
    self.OnCarouselMotiveFinishedDeleID = self.UISystem:RegisterCarouselMotiveFinishedDelegate(self, self.OnCarouselMotiveFinished)
  end
end

function c_UMG_BigMonthCard_Point:UnRegisterDelegateEvents()
  if self.UISystem and self.OnCarouselMotiveFinishedDeleID then
    self.UISystem:UnRegisterCarouselMotiveFinishedDelegate(self.OnCarouselMotiveFinishedDeleID)
    self.OnCarouselMotiveFinishedDeleID = nil
  end
end

function c_UMG_BigMonthCard_Point:BindEvent_Btn_Point_OnClicked()
  if self.UISystem then
    if self.EntryWidgetIndex then
      self.UISystem:BroadcastCarouselPointClickedEvent(self.EntryWidgetIndex + 1)
    else
      _SP.Logger.LogWarn("c_UMG_BigMonthCard_Point BindEvent_Btn_Point_OnClicked EntryWidgetIndex is nil")
    end
  else
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Point BindEvent_Btn_Point_OnClicked UISystem is nil")
  end
end

return c_UMG_BigMonthCard_Point
