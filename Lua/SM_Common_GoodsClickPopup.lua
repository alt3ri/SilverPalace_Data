local SM_Common_GoodsClickPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GoodsClickPopup.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GoodsClickPopup/SMC_Common_GoodsClickPopup"):New()
SM_Common_GoodsClickPopup.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GoodsClickPopup/SL_Common_GoodsClickPopup"):New()

function SM_Common_GoodsClickPopup:OnInitialize(MainModuleConfig)
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.GoodsClickPopupUI)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
  end
  self.SwitchStartBindId = _SP.SystemFunctionController:RegisterSwitchStartDelegate(self, self.OnSystemSwitchStart)
  self.PopupWidget = nil
  local ItemTypeEnum = _SP.DataManager.DataEnumTypeConfig.ItemType
  self.ItemTypeToPopupWidget = {
    [ItemTypeEnum.Motive] = "UMG_PurchasePopup_Weapon",
    [ItemTypeEnum.Equipment] = "UMG_PurchasePopup_Equipment",
    [ItemTypeEnum.MainEquipment] = "UMG_PurchasePopup_Equipment_Core",
    [ItemTypeEnum.CharacterCard] = "UMG_PurchasePopup_Character",
    [ItemTypeEnum.General] = "UMG_PurchasePopup_Consumable",
    [ItemTypeEnum.SatietyAttr] = "UMG_PurchasePopup_Consumable",
    [ItemTypeEnum.SatietyBuff] = "UMG_PurchasePopup_Consumable",
    [ItemTypeEnum.FixedDropAuto] = "UMG_PurchasePopup_Present"
  }
end

function SM_Common_GoodsClickPopup:OnUnInitialize()
  if self.SwitchStartBindId then
    _SP.SystemFunctionController:UnRegisterSwitchStartDelegate(self.SwitchStartBindId)
    self.SwitchStartBindId = nil
  end
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.GoodsClickPopupUI)
    self.SysControlHandle = nil
  end
end

function SM_Common_GoodsClickPopup:NeedAutoTickSystem()
  return true
end

function SM_Common_GoodsClickPopup:CloseGoodsClickPopup()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_GoodsClickPopup:OnSystemSwitchStart(FromGroup, ToGroup)
  local GroupConfig = ToGroup and _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[ToGroup]
  if self.SwitcherHandle and GroupConfig and GroupConfig.Category == _SP.SystemFunctionController.Config.GroupCategory.Mutex then
    _SP.Logger.Log("SM_Common_GoodsClickPopup:OnSystemSwitchStart close popup, switch to " .. tostring(ToGroup))
    self:CloseGoodsClickPopup()
  end
end

function SM_Common_GoodsClickPopup:ResolvePopupWidget(CommonSys, ItemID)
  if nil == CommonSys or nil == ItemID then
    return nil
  end
  local ItemTableReader = CommonSys:GetItemTableReader()
  local ItemInfo = ItemTableReader and ItemTableReader:GetItemInfoById(ItemID) or nil
  if ItemInfo and ItemInfo.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.FakeMotive then
    return "UMG_PurchasePopup_Weapon"
  end
  local ItemType = ItemInfo and ItemInfo.ItemType or CommonSys:GetItemType(ItemID)
  return ItemType and self.ItemTypeToPopupWidget[ItemType] or nil
end

function SM_Common_GoodsClickPopup:OnSystemFuncActive(Params)
  _SP.Logger.Log("SM_Common_GoodsClickPopup:OnSystemFuncActive")
  self.SwitcherHandle = Params.SwitcherHandle
  local ParamsVars = Params.ActiveParams.GoodsClickPopupUI
  local CommonSys = self:GetSubModuleSystem("GoodsClickPopup_Common")
  if nil == CommonSys then
    _SP.Logger.LogWarn("SM_Common_GoodsClickPopup:OnSystemFuncActive CommonSys is nil")
    return
  end
  self.PopupWidget = self:ResolvePopupWidget(CommonSys, ParamsVars.ItemID)
  if nil == self.PopupWidget and nil ~= ParamsVars.ItemID then
    self.PopupWidget = "UMG_PurchasePopup_Basic"
  end
  if nil == self.PopupWidget then
    _SP.Logger.LogError("Goods Detail is nil")
    self:CloseGoodsClickPopup()
    return
  end
  CommonSys:RegisterPopupInfos(ParamsVars)
  self:OpenWidget(self.PopupWidget)
end

function SM_Common_GoodsClickPopup:OnSystemFuncDeActive(Params)
  _SP.Logger.Log("SM_Common_GoodsClickPopup:OnSystemFuncDeActive")
  self.SwitcherHandle = nil
  if nil ~= self.PopupWidget then
    self:CloseWidget(self.PopupWidget)
  end
end

function SM_Common_GoodsClickPopup:OnServerRefreshGoodsData(GoodsData)
  local CommonSys = self:GetSubModuleSystem("GoodsClickPopup_Common")
  if nil == CommonSys then
    _SP.Logger.LogWarn("SM_Common_GoodsClickPopup:OnServerRefreshGoodsData CommonSys is nil")
    return
  end
  CommonSys:ApplyServerGoodsRefresh(GoodsData)
end

return SM_Common_GoodsClickPopup
