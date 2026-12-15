local c_UMG_BookDecryption_Content = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BookDecryption_Content:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Content = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_EndInspect = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_UseTip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Visibility_ImageBookContent = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_ImageBookFire = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_ImageBookPencil = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_ImageBookPage = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_OverlayText = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RenderOpacity_ImageBookFire = _SP.CommonDefine.WidgetLuaBindingType.float,
    Visibility_ButtonEndInspect = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_SizeBoxSelectTool = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_ButtonShowContent = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_TouchEventWidget = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_BookDecryption_Content:OnUnInitialize()
end

function c_UMG_BookDecryption_Content:OnShow()
  self.BookDecryptionSystem = self.ParentSubModule.SubSystems.BookDecryption
  self.DelegateIconID = {}
  self.ToolBind = {}
  self.CurrentToolID = 0
  self.UniFallViewToolListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_ToolList.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.toolSet = self.BookDecryptionSystem:GetToolSet()
  self.WidgetBP.UniFallView_ToolList:BP_SetListItems(#self.toolSet)
  self.bShowContent = false
  self:InitText()
  self:UpdateBook()
end

function c_UMG_BookDecryption_Content:OnHidden()
  self:ClearData()
end

function c_UMG_BookDecryption_Content:Button_EndInspect_OnClicked()
  self:OnEndInspect()
  self:SetWidgetLuaBindingValue("Visibility_ButtonEndInspect", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BookDecryption_Content:Button_ShowContent_OnClicked()
  self:ShowContent()
end

function c_UMG_BookDecryption_Content:On_GamePadB_Pressed()
  self:OnEndInspect()
end

function c_UMG_BookDecryption_Content:On_GamePadA_Pressed()
end

function c_UMG_BookDecryption_Content:Anim_Book_Out_OnAnimationEnd()
  self:OnClosePanel()
end

function c_UMG_BookDecryption_Content:Anim_BookDecryption_Fire_OnAnimationEnd()
  self:SetWidgetLuaBindingValue("Visibility_SizeBoxSelectTool", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Visibility_ButtonEndInspect", UE.ESlateVisibility.Visible)
end

function c_UMG_BookDecryption_Content:Anim_BookDecryption_Pencil_OnAnimationEnd()
  self:SetWidgetLuaBindingValue("Visibility_SizeBoxSelectTool", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Visibility_ButtonEndInspect", UE.ESlateVisibility.Visible)
end

function c_UMG_BookDecryption_Content:OnEntryInitialized(DelegateID, Index, Widget)
  local toolIndex = Index + 1
  local toolInfo = self.BookDecryptionSystem:GetToolInfo(self.toolSet[toolIndex])
  if not toolInfo then
    return
  end
  if toolInfo.ToolIconPath and toolInfo.ToolIconPath ~= "" then
    if self.DelegateIconID[toolIndex] then
      _SP.LoadManager:ReleaseLoadHandle(self.DelegateIconID[toolIndex])
    end
    self.DelegateIconID[toolIndex] = _SP.LoadManager:AsyncLoadAsset(toolInfo.ToolIconPath, self, self.OnToolIconLoad, {
      false,
      Widget,
      Index + 1
    }, "BookDecryption")
  else
    _SP.Logger.LogWarn("c_UMG_BookDecryption_Content:OnEntryInitialized ToolIconPath is nil")
  end
  if self.ToolBind[toolIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ToolBind[toolIndex])
  end
  self.ToolBind[toolIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_SelectTool.OnClicked, self, function()
    self:OnToolClicked(toolIndex)
  end)
  Widget.Image_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.TextBlock_ToolType:SetText(_SP.MultiLanguageManager:GetLanguageTransData(tonumber(toolInfo.ToolNameID)))
end

function c_UMG_BookDecryption_Content:OnToolClicked(toolIndex)
  if self:CheckIfShowContent() then
    return
  end
  self.CurrentToolID = self.toolSet[toolIndex]
  local toolNum = self.WidgetBP.UniFallView_ToolList:GetListItems()
  for i = 1, toolNum do
    local Widget = self.WidgetBP.UniFallView_ToolList:GetEntryWidgetFromItem(i - 1)
    if i == toolIndex then
      Widget.Image_Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Image_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if not self.CurSorWidget then
    self:InitCursor()
  else
    if self.bClearCursor then
      self:SetCursor()
    end
    self:UpdateCursor()
  end
  self.bClickTool = true
end

function c_UMG_BookDecryption_Content:Button_ToolSet_OnHover()
  if self.CurSorWidget and not self.bClickTool then
    self:ClearCursor()
  end
end

function c_UMG_BookDecryption_Content:Button_ToolSet_OnUnHover()
  if self:CheckIfShowContent() then
    return
  end
  local Pos = UE.UWidgetLayoutLibrary.GetMousePositionOnPlatform()
  local CacheGeometry = self.WidgetBP.SizeBox_SelectTool:GetCachedGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(CacheGeometry, Pos) then
    self.bClickTool = false
    self:SetCursor()
  end
end

function c_UMG_BookDecryption_Content:OnToolIconLoad(DelegateID, Object, bUpdateCursor, Widget, Index, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_BookDecryption_Content:OnToolIconLoad load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if nil == Object then
    _SP.Logger.LogError("c_UMG_BookDecryption_Content:OnToolIconLoad Object is nil, DelegateID=%s", tostring(DelegateID))
    return
  end
  if Object and Widget and not bUpdateCursor then
    Widget.Image_ToolIcon:SetBrushFromTexture(Object)
  end
  if Object and bUpdateCursor and self.CurSorWidget then
    self.CurSorWidget.Image_Cursor:SetBrushFromTexture(Object)
  end
end

function c_UMG_BookDecryption_Content:OnBookBgLoad(DelegateID, Object, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_BookDecryption_Content:OnBookBgLoad load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if Object then
    self.WidgetBP.Image_Book_Content:SetBrushFromTexture(Object)
  else
    _SP.Logger.LogError("c_UMG_BookDecryption_Content:OnBookBgLoad Object is nil, DelegateID=%s", tostring(DelegateID))
  end
end

function c_UMG_BookDecryption_Content:InitText()
  self:SetWidgetLuaBindingLocalizedText("Text_EndInspect", 1060100001)
  self:SetWidgetLuaBindingLocalizedText("Text_UseTip", 1060100002)
end

function c_UMG_BookDecryption_Content:ClearData()
  for key, value in pairs(self.DelegateIconID) do
    _SP.LoadManager:ReleaseLoadHandle(value)
  end
  self.DelegateIconID = {}
  for key, value in pairs(self.ToolBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ToolBind = {}
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewToolListHandle)
  if self.CursorIconDelegateId then
    _SP.LoadManager:ReleaseLoadHandle(self.CursorIconDelegateId)
    self.CursorIconDelegateId = nil
  end
  if self.BookBgLoadDelegateID then
    _SP.LoadManager:ReleaseLoadHandle(self.BookBgLoadDelegateID)
    self.BookBgLoadDelegateID = nil
  end
  self:ClearCursor()
  self.CurrentToolID = 0
  self:DestroyCursorPool()
end

function c_UMG_BookDecryption_Content:UpdateBook()
  local fileInfo = self.BookDecryptionSystem:GetFileInfo()
  if fileInfo.BGImagePath then
    if self.BookBgLoadDelegateID then
      _SP.LoadManager:ReleaseLoadHandle(self.BookBgLoadDelegateID)
    end
    self.BookBgLoadDelegateID = _SP.LoadManager:AsyncLoadAsset(fileInfo.BGImagePath, self, self.OnBookBgLoad, {}, "BookDecryption")
  end
  self:SetWidgetLuaBindingValue("Visibility_OverlayText", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Visibility_ButtonEndInspect", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Visibility_SizeBoxSelectTool", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Visibility_ImageBookPencil", UE.ESlateVisibility.Collapsed)
  local OcclusionType = self.BookDecryptionSystem:GetOcclusionType(fileInfo.OcclusionID[1])
  if OcclusionType == _SP.DataManager.DataEnumTypeConfig.BookOcclusionType.Graffiti then
    self:SetWidgetLuaBindingValue("Visibility_ImageBookContent", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Visibility_ImageBookPage", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Visibility_ImageBookFire", UE.ESlateVisibility.Collapsed)
  elseif OcclusionType == _SP.DataManager.DataEnumTypeConfig.BookOcclusionType.Blood then
    self:SetWidgetLuaBindingValue("Visibility_ImageBookContent", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Visibility_ImageBookPage", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Visibility_ImageBookFire", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("RenderOpacity_ImageBookFire", 1)
  end
end

function c_UMG_BookDecryption_Content:UpdateFocus()
end

function c_UMG_BookDecryption_Content:InitCursor()
  if self.CurSorWidget then
    return
  end
  if self.CursorHandle then
    self:TryPickAndApplyCursor()
    return
  end
  local PoolHandle = _SP.UIManager:CreateUIPool(self.ParentSubModule.SubModuleConfig.CurSorWidgetPath, 1, self.ParentSubModule, nil, self, self.OnCursorCreated)
  if not PoolHandle then
    _SP.Logger.LogWarn("c_UMG_BookDecryption_Content:InitCursor CreateUIPool failed")
    return
  end
  self.CursorHandle = PoolHandle
end

function c_UMG_BookDecryption_Content:OnCursorCreated(UIPoolHandle)
  if not UIPoolHandle then
    _SP.Logger.LogWarn("c_UMG_BookDecryption_Content:OnCursorCreated UIPoolHandle is nil")
    return
  end
  self.CursorHandle = UIPoolHandle
  self:TryPickAndApplyCursor()
end

function c_UMG_BookDecryption_Content:OnCursorPoolExpansion(handleID)
  self:TryPickAndApplyCursor()
end

function c_UMG_BookDecryption_Content:TryPickAndApplyCursor()
  local PoolHandle = self.CursorHandle
  if not PoolHandle or not PoolHandle:IsCreateFinishedAndIdle() then
    return
  end
  if self.CurSorWidget then
    self:SetCursor()
    self:UpdateCursor()
    return
  end
  local Widget = PoolHandle:Pick(self.ParentSubModule, self)
  if not Widget then
    _SP.UIManager:ExpandUIPoolAsync(PoolHandle, 1, self, self.OnCursorPoolExpansion)
    return
  end
  self.CurSorWidget = Widget
  self:SetCursor()
  self:UpdateCursor()
end

function c_UMG_BookDecryption_Content:DestroyCursorPool()
  if self.CurSorWidget and self.CursorHandle then
    self.CursorHandle:Push(self.CurSorWidget)
  end
  self.CurSorWidget = nil
  if self.CursorHandle then
    _SP.UIManager:DestroyUIPool(self.CursorHandle)
    self.CursorHandle = nil
  end
end

function c_UMG_BookDecryption_Content:SetCursor()
  if not self.CurSorWidget then
    return
  end
  _SP.Logger.LogFormat("c_UMG_BookDecryption_Content:SetCursor")
  self.bClearCursor = false
  _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(self.CurSorWidget)
  self.CurSorWidget.SizeBox:SetWidthOverride(50)
  self.CurSorWidget.SizeBox:SetHeightOverride(50)
  self:SetWidgetLuaBindingValue("Visibility_ButtonShowContent", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Visibility_TouchEventWidget", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BookDecryption_Content:UpdateCursor()
  local toolInfo = self.BookDecryptionSystem:GetToolInfo(self.CurrentToolID)
  if not toolInfo then
    return
  end
  _SP.Logger.LogFormat("c_UMG_BookDecryption_Content:UpdateCursor")
  if self.CursorIconDelegateId then
    _SP.LoadManager:ReleaseLoadHandle(self.CursorIconDelegateId)
  end
  self.CursorIconDelegateId = _SP.LoadManager:AsyncLoadAsset(toolInfo.ToolIconPath, self, self.OnToolIconLoad, {true}, "BookDecryption")
end

function c_UMG_BookDecryption_Content:OnTouchStarted()
end

function c_UMG_BookDecryption_Content:OnTouchMoved(DelegateID, TouchInfo, TouchPos)
  local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.CurSorWidget)
  local CacheGeometry = self.WidgetBP.CanvasPanel_Touch:GetCachedGeometry()
  local localPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(CacheGeometry, TouchInfo.CurrentStayPos)
  slot:SetPosition(localPos)
end

function c_UMG_BookDecryption_Content:OnTouchEnded(DelegateID, TouchInfo, TouchPos)
  local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.CurSorWidget)
  local localPos = slot:GetPosition()
  self:CheckTouchPos(localPos)
end

function c_UMG_BookDecryption_Content:CheckTouchPos(TouchEndPos)
  local buttonSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Button_ShowContent)
  local buttonSize = buttonSlot:GetSize()
  local buttonLUPos = UE.USlateBlueprintLibrary.GetLocalTopLeft(self.WidgetBP.Button_ShowContent:GetCachedGeometry())
  local buttonRDPos = UE.FVector2D(buttonLUPos.X + buttonSize.X, buttonLUPos.Y + buttonSize.Y)
  if TouchEndPos.X > buttonLUPos.X and TouchEndPos.X < buttonRDPos.X and TouchEndPos.Y > buttonLUPos.Y and TouchEndPos.Y < buttonRDPos.Y then
    self:ShowContent()
  end
end

function c_UMG_BookDecryption_Content:ShowContent()
  if self:CheckIfShowContent() then
    return
  end
  _SP.Logger.LogFormat("c_UMG_BookDecryption_Content:ShowContent Start")
  self.bShowContent = true
  local fileInfo = self.BookDecryptionSystem:GetFileInfo()
  if not fileInfo then
    _SP.Logger.LogFormat("c_UMG_BookDecryption_Content:ShowContent failed, cause fileInfo is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Visibility_OverlayText", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Visibility_ButtonEndInspect", UE.ESlateVisibility.SelfHitTestInvisible)
  local OcclusionType = self.BookDecryptionSystem:GetOcclusionType(fileInfo.OcclusionID[1])
  if OcclusionType == _SP.DataManager.DataEnumTypeConfig.BookOcclusionType.Graffiti then
    self:SetWidgetLuaBindingValue("Visibility_ImageBookPencil", UE.ESlateVisibility.SelfHitTestInvisible)
    self:PlayAnimation("Anim_BookDecryption_Pencil")
  elseif OcclusionType == _SP.DataManager.DataEnumTypeConfig.BookOcclusionType.Blood then
    self:SetWidgetLuaBindingValue("RenderOpacity_ImageBookFire", 0)
    self:PlayAnimation("Anim_BookDecryption_Fire")
  end
  if fileInfo.TranslationTextID then
    self:SetWidgetLuaBindingLocalizedText("Text_Content", fileInfo.TranslationTextID)
  end
  self:ClearCursor()
  self:OnBookDecryptionFinished()
end

function c_UMG_BookDecryption_Content:OnBookDecryptionFinished()
  self.BookDecryptionSystem.OnBookDecryptionFinishDelegate:Broadcast(self.BookDecryptionSystem.FileID)
end

function c_UMG_BookDecryption_Content:ClearCursor()
  if self.bClearCursor then
    return
  end
  _SP.Logger.LogFormat("c_UMG_BookDecryption_Content:ClearCursor")
  self.bClearCursor = true
  _SP.UIManager:SetDefaultTypeSoftwareMouseCursorWidget(nil)
end

function c_UMG_BookDecryption_Content:CheckIfShowContent()
  return self.bShowContent
end

function c_UMG_BookDecryption_Content:OnEndInspect()
  if self.bClose then
    return
  end
  self.bClose = true
  self:PlayAnimation("Anim_Book_Out")
end

function c_UMG_BookDecryption_Content:OnClosePanel()
  _SP.ModuleManager:StartSwitchSubModuleGroup({"CommonUI"}, {
    "BookDecryption"
  })
end

return c_UMG_BookDecryption_Content
