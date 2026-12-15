local c_UMG_UIPollV2Test_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local NO_CTRL_ITEM_PATH = "/Game/UI/Common/UIBP_P/MainModule_UINavigationTest/SM_UINT_UIPoolV2Test/UMG_UIPollV2Test_Item_NoCtrl.UMG_UIPollV2Test_Item_NoCtrl_C"
local NO_CTRL_POOL_NUM = 10
local NO_CTRL_EXPAND_NUM = 5
local WITH_CTRL_CONTROLLER_NAME = "UMG_UIPollV2Test_Item_WithCtrl"
local WITH_CTRL_POOL_NUM = 10
local WITH_CTRL_EXPAND_NUM = 5

function c_UMG_UIPollV2Test_Main:OnInitialize(WaitingList)
  self.GeneratedVMBindInfo_ReadOnly = {
    SPButton_NoCtrl_Add_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPButton_NoCtrl_Add_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPButton_NoCtrl_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPButton_NoCtrl_Add_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPButton_NoCtrl_Add_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPButton_NoCtrl_Del_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPButton_NoCtrl_Del_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPButton_NoCtrl_Del_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPButton_NoCtrl_Del_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPButton_NoCtrl_Del_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPButton_NoCtrl_Clear_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPButton_NoCtrl_Clear_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPButton_NoCtrl_Clear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPButton_NoCtrl_Clear_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPButton_NoCtrl_Clear_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Wrap_NoCtrl_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Wrap_NoCtrl_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Wrap_NoCtrl_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Wrap_NoCtrl_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPButton_WithCtrl_Add_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPButton_WithCtrl_Add_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPButton_WithCtrl_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPButton_WithCtrl_Add_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPButton_WithCtrl_Add_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPButton_WithCtrl_Del_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPButton_WithCtrl_Del_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPButton_WithCtrl_Del_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPButton_WithCtrl_Del_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPButton_WithCtrl_Del_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPButton_WithCtrl_Clear_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPButton_WithCtrl_Clear_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPButton_WithCtrl_Clear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPButton_WithCtrl_Clear_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPButton_WithCtrl_Clear_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Wrap_WithCtrl_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Wrap_WithCtrl_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Wrap_WithCtrl_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Wrap_WithCtrl_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPButton_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPButton_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SPButton_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPButton_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPButton_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.NoCtrlUsingWidgets = {}
  self.NoCtrlSerial = 0
  self.WithCtrlUsingWidgets = {}
  self.WithCtrlSerial = 0
  if nil ~= WaitingList then
    self.NoCtrlPoolWaitHandle = WaitingList:RegisterWaitingList("UIPoolV2Test_NoCtrl")
  end
  self.NoCtrlPoolHandle = _SP.UIManager:CreateUIPool(NO_CTRL_ITEM_PATH, NO_CTRL_POOL_NUM, self.ParentSubModule, nil, self, self.OnNoCtrlPoolCreated)
  if nil == self.NoCtrlPoolHandle then
    _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Main:OnInitialize CreateUIPool NoCtrl failed")
    self:FinishNoCtrlPoolWaiting()
  end
  self.WithCtrlDynamicConfig = self:GetWithCtrlDynamicConfig()
  if nil == self.WithCtrlDynamicConfig then
    _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Main:OnInitialize WithCtrl DynamicWidgetList config missing")
  else
    if nil ~= WaitingList then
      self.WithCtrlPoolWaitHandle = WaitingList:RegisterWaitingList("UIPoolV2Test_WithCtrl")
    end
    self.WithCtrlPoolHandle = _SP.UIManager:CreateUIPool(self.WithCtrlDynamicConfig.WidgetPath, WITH_CTRL_POOL_NUM, self.ParentSubModule, self.WithCtrlDynamicConfig.LuaFile, self, self.OnWithCtrlPoolCreated)
    if nil == self.WithCtrlPoolHandle then
      _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Main:OnInitialize CreateUIPool WithCtrl failed")
      self:FinishWithCtrlPoolWaiting()
    end
  end
end

function c_UMG_UIPollV2Test_Main:GetWithCtrlDynamicConfig()
  local cfgList = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.DynamicWidgetList
  if nil == cfgList then
    return nil
  end
  for i = 1, #cfgList do
    local cfg = cfgList[i]
    if nil ~= cfg and cfg.ControllerName == WITH_CTRL_CONTROLLER_NAME then
      return cfg
    end
  end
  return nil
end

function c_UMG_UIPollV2Test_Main:OnNoCtrlPoolCreated(handle)
  self.NoCtrlPoolHandle = handle
  _SP.Logger.LogFormat("c_UMG_UIPollV2Test_Main:OnNoCtrlPoolCreated HandleID=%s FreeNum=%s", tostring(handle and handle.HandleID), tostring(handle and handle:GetFreeNum()))
  self:FinishNoCtrlPoolWaiting()
end

function c_UMG_UIPollV2Test_Main:FinishNoCtrlPoolWaiting()
  if self.NoCtrlPoolWaitHandle ~= nil then
    self.NoCtrlPoolWaitHandle:OnWaitingOver()
    self.NoCtrlPoolWaitHandle = nil
  end
end

function c_UMG_UIPollV2Test_Main:OnWithCtrlPoolCreated(handle)
  self.WithCtrlPoolHandle = handle
  _SP.Logger.LogFormat("c_UMG_UIPollV2Test_Main:OnWithCtrlPoolCreated HandleID=%s FreeNum=%s", tostring(handle and handle.HandleID), tostring(handle and handle:GetFreeNum()))
  self:FinishWithCtrlPoolWaiting()
end

function c_UMG_UIPollV2Test_Main:FinishWithCtrlPoolWaiting()
  if self.WithCtrlPoolWaitHandle ~= nil then
    self.WithCtrlPoolWaitHandle:OnWaitingOver()
    self.WithCtrlPoolWaitHandle = nil
  end
end

function c_UMG_UIPollV2Test_Main:OnUnInitialize()
  self:FinishNoCtrlPoolWaiting()
  self:FinishWithCtrlPoolWaiting()
  self:ClearNoCtrlWidgets()
  self:ClearWithCtrlWidgets()
  if self.NoCtrlPoolHandle ~= nil then
    _SP.UIManager:DestroyUIPool(self.NoCtrlPoolHandle)
    self.NoCtrlPoolHandle = nil
  end
  if nil ~= self.WithCtrlPoolHandle then
    _SP.UIManager:DestroyUIPool(self.WithCtrlPoolHandle)
    self.WithCtrlPoolHandle = nil
  end
  self.NoCtrlUsingWidgets = nil
  self.NoCtrlSerial = nil
  self.WithCtrlUsingWidgets = nil
  self.WithCtrlSerial = nil
  self.WithCtrlDynamicConfig = nil
end

function c_UMG_UIPollV2Test_Main:OnShow()
end

function c_UMG_UIPollV2Test_Main:OnHidden()
end

function c_UMG_UIPollV2Test_Main:GetNoCtrlWrapBox()
  return self.WidgetBP and self.WidgetBP.Wrap_NoCtrl or nil
end

function c_UMG_UIPollV2Test_Main:GetWithCtrlWrapBox()
  return self.WidgetBP and self.WidgetBP.Wrap_WithCtrl or nil
end

function c_UMG_UIPollV2Test_Main:BindEvent_SPButton_NoCtrl_Add_OnClicked()
  local pool = self.NoCtrlPoolHandle
  local wrap = self:GetNoCtrlWrapBox()
  if nil == pool or nil == wrap then
    _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Main:NoCtrl_Add pool or Wrap_NoCtrl nil")
    return
  end
  if not pool:IsCreateFinishedAndIdle() then
    _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Main:NoCtrl_Add pool not CreateFinishedAndIdle CreateFinished=%s Expanding=%s", tostring(pool.bCreateFinished), tostring(pool:IsExpanding()))
    return
  end
  local widget = pool:Pick(self.ParentSubModule, self)
  if nil == widget then
    _SP.Logger.LogFormat("c_UMG_UIPollV2Test_Main:NoCtrl_Add Pick failed, expand +%d FreeNum=%s", NO_CTRL_EXPAND_NUM, tostring(pool:GetFreeNum()))
    _SP.UIManager:ExpandUIPoolAsync(pool, NO_CTRL_EXPAND_NUM, self, self.OnNoCtrlPoolExpanded)
    return
  end
  wrap:AddChild(widget)
  self.NoCtrlSerial = (self.NoCtrlSerial or 0) + 1
  if nil ~= widget.SPText_Desc then
    widget.SPText_Desc:SetText(tostring(self.NoCtrlSerial))
  end
  self.NoCtrlUsingWidgets[#self.NoCtrlUsingWidgets + 1] = widget
end

function c_UMG_UIPollV2Test_Main:OnNoCtrlPoolExpanded(handleID)
  local pool = self.NoCtrlPoolHandle
  _SP.Logger.LogFormat("c_UMG_UIPollV2Test_Main:OnNoCtrlPoolExpanded HandleID=%s FreeNum=%s", tostring(handleID), tostring(pool and pool:GetFreeNum()))
  self:BindEvent_SPButton_NoCtrl_Add_OnClicked()
end

function c_UMG_UIPollV2Test_Main:BindEvent_SPButton_NoCtrl_Del_OnClicked()
  local pool = self.NoCtrlPoolHandle
  local usingList = self.NoCtrlUsingWidgets
  if nil == pool or nil == usingList or 0 == #usingList then
    return
  end
  local widget = usingList[#usingList]
  usingList[#usingList] = nil
  pool:Push(widget)
end

function c_UMG_UIPollV2Test_Main:BindEvent_SPButton_NoCtrl_Clear_OnClicked()
  self:ClearNoCtrlWidgets()
end

function c_UMG_UIPollV2Test_Main:BindEvent_SPButton_WithCtrl_Add_OnClicked()
  local pool = self.WithCtrlPoolHandle
  local wrap = self:GetWithCtrlWrapBox()
  local cfg = self.WithCtrlDynamicConfig
  if nil == pool or nil == wrap or nil == cfg then
    _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Main:WithCtrl_Add pool/Wrap/config nil")
    return
  end
  if not pool:IsCreateFinishedAndIdle() then
    _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Main:WithCtrl_Add pool not CreateFinishedAndIdle CreateFinished=%s Expanding=%s", tostring(pool.bCreateFinished), tostring(pool:IsExpanding()))
    return
  end
  self.WithCtrlSerial = (self.WithCtrlSerial or 0) + 1
  local serial = self.WithCtrlSerial
  local widget, controllerID = pool:Pick(self.ParentSubModule, self)
  if nil == widget then
    self.WithCtrlSerial = serial - 1
    _SP.Logger.LogFormat("c_UMG_UIPollV2Test_Main:WithCtrl_Add Pick failed, expand +%d FreeNum=%s", WITH_CTRL_EXPAND_NUM, tostring(pool:GetFreeNum()))
    _SP.UIManager:ExpandUIPoolAsync(pool, WITH_CTRL_EXPAND_NUM, self, self.OnWithCtrlPoolExpanded)
    return
  end
  wrap:AddChild(widget)
  local itemCtrl = self.ViewModel and self.ViewModel:GetWidgetLuaObjectByID(controllerID)
  if nil ~= itemCtrl and nil ~= itemCtrl.FormatView then
    itemCtrl:FormatView({WithCtrlSerial = serial})
  else
    _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Main:WithCtrl_Add FormatView missing ControllerID=%s", tostring(controllerID))
  end
  self.WithCtrlUsingWidgets[#self.WithCtrlUsingWidgets + 1] = widget
end

function c_UMG_UIPollV2Test_Main:OnWithCtrlPoolExpanded(handleID)
  local pool = self.WithCtrlPoolHandle
  _SP.Logger.LogFormat("c_UMG_UIPollV2Test_Main:OnWithCtrlPoolExpanded HandleID=%s FreeNum=%s", tostring(handleID), tostring(pool and pool:GetFreeNum()))
  self:BindEvent_SPButton_WithCtrl_Add_OnClicked()
end

function c_UMG_UIPollV2Test_Main:BindEvent_SPButton_WithCtrl_Del_OnClicked()
  local pool = self.WithCtrlPoolHandle
  local usingList = self.WithCtrlUsingWidgets
  if nil == pool or nil == usingList or 0 == #usingList then
    return
  end
  local widget = usingList[#usingList]
  usingList[#usingList] = nil
  pool:Push(widget)
end

function c_UMG_UIPollV2Test_Main:BindEvent_SPButton_WithCtrl_Clear_OnClicked()
  self:ClearWithCtrlWidgets()
end

function c_UMG_UIPollV2Test_Main:BindEvent_SPButton_Close_OnClicked()
  _SP.ModuleManager:StartSwitchSubModuleGroup({}, {
    "UIPoolV2Test"
  })
end

function c_UMG_UIPollV2Test_Main:ClearNoCtrlWidgets()
  local pool = self.NoCtrlPoolHandle
  local usingList = self.NoCtrlUsingWidgets
  if nil == pool or nil == usingList then
    return
  end
  for i = #usingList, 1, -1 do
    pool:Push(usingList[i])
    usingList[i] = nil
  end
end

function c_UMG_UIPollV2Test_Main:ClearWithCtrlWidgets()
  local pool = self.WithCtrlPoolHandle
  local usingList = self.WithCtrlUsingWidgets
  if nil == pool or nil == usingList then
    return
  end
  for i = #usingList, 1, -1 do
    pool:Push(usingList[i])
    usingList[i] = nil
  end
end

return c_UMG_UIPollV2Test_Main
