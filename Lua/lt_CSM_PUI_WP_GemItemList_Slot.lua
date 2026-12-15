local lt_CSM_PUI_WP_GemItemList_Slot = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function lt_CSM_PUI_WP_GemItemList_Slot:OnConstruct_Extend(GemInfoList)
  self.GemInfoList = {}
  self.bMerge = false
  self.Delegate_Clicked = _SP.DeclarationUtil.LuaDelegate()
  if self.WidgetBP.Btn_ClickArea then
    self.OnButtonClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_ClickArea.OnClicked, self, self.OnButtonClicked)
  end
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.GemDataModule = self:GetOtherSubModule("WantedPosterGemSystem")
  self:SetGemInfoList(GemInfoList)
  self:SetIsSelected(false, true)
end

function lt_CSM_PUI_WP_GemItemList_Slot:OnDestruct_Extend()
  self.Delegate_Clicked:UnBind()
  self:ClearGemInfoList()
  if self.OnButtonClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnButtonClickedHandle)
    self.OnButtonClickedHandle = nil
  end
end

function lt_CSM_PUI_WP_GemItemList_Slot:ClearGemInfoList()
  for index, GemInfo in pairs(self.GemInfoList) do
    if GemInfo.EntryController then
      GemInfo.EntryController:Release()
      GemInfo.EntryController = nil
    end
  end
  self.GemInfoList = {}
end

function lt_CSM_PUI_WP_GemItemList_Slot:SetGemInfoList(GemInfoList)
  if not GemInfoList then
    return
  end
  self:ClearGemInfoList()
  self.GemInfoList = _SP.DeepCopyTable(GemInfoList, {})
  if 3 == #self.GemInfoList then
    if self.WidgetBP.Img_Add and self.WidgetBP.UMG_GemInfoMini_2 then
      self.WidgetBP.Img_Add:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.UMG_GemInfoMini_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.bMerge = true
  else
    if self.WidgetBP.Img_Add and self.WidgetBP.UMG_GemInfoMini_2 then
      self.WidgetBP.Img_Add:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.UMG_GemInfoMini_2:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.bMerge = false
  end
  for index, GemInfo in pairs(self.GemInfoList) do
    local Widget
    if 2 == index and #self.GemInfoList < 3 then
      Widget = self.WidgetBP.UMG_GemInfoMini_3
    else
      Widget = self.WidgetBP["UMG_GemInfoMini_" .. tostring(index)]
    end
    if Widget and self.PlatformUIModule then
      if not GemInfo.GemLevel then
        GemInfo.GemLevel = 1
        if self.GemDataModule then
          GemInfo.GemLevel = self.GemDataModule:GetGemLevel(GemInfo.GemID) or 1
        end
      end
      GemInfo.EntryController = self.PlatformUIModule:GetWidgetController("WantedPoster_GemItem_Mini", Widget, GemInfo.GemID, GemInfo.GemLevel)
    end
  end
end

function lt_CSM_PUI_WP_GemItemList_Slot:SetIsSelected(bIsSelected, bNoAnimation)
  if not self.WidgetBP.Select then
    return
  end
  if bIsSelected then
    self.WidgetBP:StopAnimation(self.WidgetBP.Select)
    if bNoAnimation then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select, self.WidgetBP.Select:GetEndTime())
    else
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select)
    end
  else
    self.WidgetBP:StopAnimation(self.WidgetBP.Select)
    if bNoAnimation then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select, self.WidgetBP.Select:GetEndTime(), 1, 1)
    else
      self.WidgetBP:PlayAnimation(self.WidgetBP.Select, 0, 1, 1)
    end
  end
  if self.WidgetBP.Btn_ClickArea then
    if bIsSelected then
      self.WidgetBP.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.WidgetBP.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Visible)
    end
  end
  if self.bMerge then
    if bIsSelected then
      for index, GemInfo in pairs(self.GemInfoList) do
        if GemInfo.EntryController then
          GemInfo.EntryController:SetShowDetail(index < 3)
        end
      end
    else
      for index, GemInfo in pairs(self.GemInfoList) do
        if GemInfo.EntryController then
          GemInfo.EntryController:SetShowDetail(false)
        end
      end
    end
  end
end

function lt_CSM_PUI_WP_GemItemList_Slot:BindClickEvent(LuaObject, Callback, ...)
  self.Delegate_Clicked:Bind(LuaObject, Callback, ...)
end

function lt_CSM_PUI_WP_GemItemList_Slot:UnBindClickEvent()
  self.Delegate_Clicked:UnBind()
end

function lt_CSM_PUI_WP_GemItemList_Slot:OnButtonClicked()
  self.Delegate_Clicked:ExecuteIfBind()
end

return lt_CSM_PUI_WP_GemItemList_Slot
