local c_UMG_Common_PaginationIndicator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_PaginationIndicator:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.TotalCount = 0
  self.CurrentSelectIndex = 1
  self._OnListInitFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function c_UMG_Common_PaginationIndicator:OnUnInitialize()
  self:UnRegisterListDelegate()
end

function c_UMG_Common_PaginationIndicator:OnShow()
  local UniFallView = self.WidgetBP and self.WidgetBP.UniFallView
  if not UniFallView then
    return
  end
  self._ListInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(UniFallView.BP_OnEntryInitialized, self, self._OnNativeListInitialized)
  self._ListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(UniFallView.BP_OnListInitFinished, self, self._OnNativeListInitFinished)
  self._ListInitFinishedBindID = self:RegisterOnListInitFinished(self, self._OnSelfDotInitRefresh)
end

function c_UMG_Common_PaginationIndicator:OnHidden()
  self:UnRegisterListDelegate()
end

function c_UMG_Common_PaginationIndicator:UnRegisterListDelegate()
  local UniFallView = self.WidgetBP and self.WidgetBP.UniFallView
  if UniFallView and self._ListInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ListInitializedHandle)
    self._ListInitializedHandle = nil
  end
  if UniFallView and self._ListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._ListInitFinishedHandle)
    self._ListInitFinishedHandle = nil
  end
  if nil ~= self._ListInitFinishedBindID then
    self:UnRegisterOnListInitFinished(self._ListInitFinishedBindID)
    self._ListInitFinishedBindID = nil
  end
end

function c_UMG_Common_PaginationIndicator:InitPointWidget(TableLength, DefaultIndex)
  self.TotalCount = TableLength or 0
  self.CurrentSelectIndex = math.max(1, DefaultIndex or 1)
  if self.WidgetBP and self.WidgetBP.UniFallView then
    self.WidgetBP.UniFallView:BP_ResetItems(self.TotalCount)
  end
end

function c_UMG_Common_PaginationIndicator:SetNewIndex(NewIndex)
  NewIndex = NewIndex or 1
  if NewIndex < 1 or NewIndex > self.TotalCount then
    _SP.Logger.LogWarn("c_UMG_Common_PaginationIndicator:SetNewIndex invalid index = " .. tostring(NewIndex))
    return
  end
  local OldIndex = self.CurrentSelectIndex
  if OldIndex == NewIndex then
    return
  end
  self.CurrentSelectIndex = NewIndex
  self:_UpdateDotAnim(OldIndex, NewIndex)
end

function c_UMG_Common_PaginationIndicator:RegisterOnListInitFinished(LuaObject, Callback, ...)
  return self._OnListInitFinishedDelegate:Register(LuaObject, Callback, ...)
end

function c_UMG_Common_PaginationIndicator:UnRegisterOnListInitFinished(BindID)
  if self._OnListInitFinishedDelegate ~= nil then
    self._OnListInitFinishedDelegate:UnRegister(BindID)
  end
end

function c_UMG_Common_PaginationIndicator:_OnNativeListInitFinished()
  self._OnListInitFinishedDelegate:Broadcast()
end

function c_UMG_Common_PaginationIndicator:_OnNativeListInitialized(DelegateID, Index, Widget)
  Widget.SizeBox_Light:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.SizeBox_Grey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Common_PaginationIndicator:_OnSelfDotInitRefresh()
  self:_RefreshDotByIndex(self.CurrentSelectIndex)
end

function c_UMG_Common_PaginationIndicator:_UpdateDotAnim(OldIndex, NewIndex)
  local DotUniFallView = self.WidgetBP and self.WidgetBP.UniFallView
  if not DotUniFallView then
    return
  end
  local LastPointWidget = DotUniFallView:GetEntryWidgetFromItem(OldIndex - 1)
  local CurrentPointWidget = DotUniFallView:GetEntryWidgetFromItem(NewIndex - 1)
  if LastPointWidget then
    LastPointWidget.SizeBox_Light:SetVisibility(UE.ESlateVisibility.Collapsed)
    LastPointWidget.SizeBox_Grey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    LastPointWidget:StopAnimation(LastPointWidget.Anim_Change)
  end
  if CurrentPointWidget then
    CurrentPointWidget.SizeBox_Light:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    CurrentPointWidget.SizeBox_Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
    CurrentPointWidget:PlayAnimation(CurrentPointWidget.Anim_Change)
  end
end

function c_UMG_Common_PaginationIndicator:_RefreshDotByIndex(SelectIndex)
  local DotUniFallView = self.WidgetBP and self.WidgetBP.UniFallView
  if not DotUniFallView then
    return
  end
  for i = 0, self.TotalCount - 1 do
    local ItemWidget = DotUniFallView:GetEntryWidgetFromItem(i)
    if ItemWidget then
      if i + 1 == SelectIndex then
        ItemWidget.SizeBox_Light:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        ItemWidget.SizeBox_Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        ItemWidget.SizeBox_Light:SetVisibility(UE.ESlateVisibility.Collapsed)
        ItemWidget.SizeBox_Grey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
end

return c_UMG_Common_PaginationIndicator
