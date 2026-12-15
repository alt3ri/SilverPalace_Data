local c_UMG_GetPreciousItemTip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GetPreciousItemTip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WS_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Image_element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_Element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local InputBindingList = {
    {
      LogicKey = "LK_Gamepad_View",
      TriggerType = UE.ESPUIInputTriggerType.Click
    },
    {
      LogicKey = "LK_Key_H",
      TriggerType = UE.ESPUIInputTriggerType.Click
    }
  }
  _SP.UIManager:RegisterUIInputBindingList(self.ControllerID, InputBindingList, false)
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
  self._player_detail_data_module = self:GetOtherSubModule("PlayerDetailDataModule")
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_Text_InputPrompt_Text", 1010500019)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function c_UMG_GetPreciousItemTip:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
  if self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotNewRegisterId)
    self.RedDotNewRegisterId = nil
    self.RedDotUIModule:RemoveAllDynamicRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem)
  end
end

function c_UMG_GetPreciousItemTip:OnLoadData(TipInfo)
  self.Info = {}
  self.LoadCount = 0
  if TipInfo.TipType == self.ParentSubModule.SubModuleConfig.PreciousItemType.Item then
    self.Info.Type = self.ParentSubModule.SubModuleConfig.PreciousItemType.Item
    self.LoadCountMax = 1
    self.Info.ItemID = TipInfo.id
    local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, self.Info.ItemID)
    self.Info.Name = ItemInfo.id
    self:SetWidgetLuaBindingValue("Image_element_Visibility", UE.ESlateVisibility.Collapsed)
    local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
    local ItemInfo_C = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(self.Info.ItemID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, self.Info.ItemID)
    local IconPath = ItemInfo_C.Icon
    self.IconLoad:LoadIcon(IconPath, self, self.OnItemLoadedFinish)
  elseif TipInfo.TipType == self.ParentSubModule.SubModuleConfig.PreciousItemType.VehicleUnlock then
    self.Info.Type = self.ParentSubModule.SubModuleConfig.PreciousItemType.VehicleUnlock
    self.LoadCountMax = 1
    self.Info.VehicleSkinID = TipInfo.id
    local VehicleSkinInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, self.Info.VehicleSkinID)
    if not VehicleSkinInfo then
      _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip:VehicleUnlock P_VehicleSkinTable row is nil, SkinID=%s", tostring(self.Info.VehicleSkinID))
    else
      local GoodsID = tonumber(VehicleSkinInfo.GoodsId)
      if not GoodsID or GoodsID <= 0 then
        _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip:VehicleUnlock GoodsId is invalid, SkinID=%s", tostring(self.Info.VehicleSkinID))
      else
        self.Info.ItemID = GoodsID
        local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
        local ItemInfo_C = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(GoodsID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, GoodsID)
        if not ItemInfo_C then
          _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip:VehicleUnlock C_ItemUITable row is nil, GoodsID=%s", tostring(GoodsID))
        else
          self.Info.Name = _SP.MultiLanguageManager:GetLanguageTransData(VehicleSkinInfo.SkinName)
          local Rare = ItemInfo_C.Rare
          self:SetWidgetLuaBindingValue("WS_Quality_ActiveWidgetIndex", 5 - Rare)
          self:SetWidgetLuaBindingValue("SizeBox_Element_Visibility", UE.ESlateVisibility.Collapsed)
          self:SetWidgetLuaBindingLocalizedText("TextBlock_Desc_Text", 1671000022)
          local IconPath = ItemInfo_C.HudIcon
          if type(IconPath) == "string" and "" ~= IconPath then
            self.IconLoad:LoadIcon(IconPath, self, self.OnItemLoadedFinish)
          else
            _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip:VehicleUnlock Icon is nil or empty, GoodsID=%s", tostring(GoodsID))
          end
        end
      end
    end
  elseif TipInfo.TipType == self.ParentSubModule.SubModuleConfig.PreciousItemType.Character then
    self.Info.Type = self.ParentSubModule.SubModuleConfig.PreciousItemType.Character
    self.LoadCountMax = 2
    self.Info.ItemID = TipInfo.id
    local CharacterCardInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, self.Info.ItemID)
    local CharacterID = tonumber(CharacterCardInfo.Param[1])
    local CharacterInfo_C = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
    local CharacterInfo_P = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterID)
    if CharacterID == self._player_detail_data_module:GetCurrentMainCharacterID() then
      local player_info = _SP.NetWork:GetPlayerInfo()
      self.Info.Name = nil ~= player_info and player_info.role_name or nil
    else
      self.Info.Name = self._player_detail_data_module:GetCharacterNameFromTable(CharacterID)
    end
    local Identity = CharacterInfo_P.Identity_Type
    local Element = CharacterInfo_P.Element_Type
    local Rare = CharacterInfo_P.Rare_Type
    self.Info.Desc = self.ParentSubModule.SubModuleConfig.CharacterIdentityIcon[Identity]
    self:SetWidgetLuaBindingValue("WS_Quality_ActiveWidgetIndex", 5 - Rare)
    self:SetWidgetLuaBindingValue("Image_element_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("TextBlock_Desc_Text", self.Info.Desc)
    local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, Element)
    if ElementInfo and ElementInfo.ElementIconColor then
      self.IconLoad:LoadIcon(ElementInfo.ElementIconColor, self, self.OnElementLoadedFinish)
    end
    local CardIcon = _SP.UIManager.UIIconManager:GetCharacterCardIcon(CharacterID)
    local IconPath = CardIcon
    self.IconLoad:LoadIcon(IconPath, self, self.OnCharacterLoadedFinish)
  else
    _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip:OnLoadData TipInfo.TipType is error")
  end
  self.Info.Num = TipInfo.num
  self.Info.New = TipInfo.bIsNew
  if self.Info.New and self.Info.ItemID then
    self:RegisterRedDotNew(self.Info.ItemID, self.WidgetBP)
  end
  self:SetWidgetLuaBindingValue("TextBlock_Name_Text", self.Info.Name)
end

function c_UMG_GetPreciousItemTip:OnCharacterLoadedFinish(Image)
  local ImageItem = self.WidgetBP and self.WidgetBP.Image_Item
  local HeadMaterial = ImageItem and ImageItem:GetDynamicMaterial()
  if Image and HeadMaterial then
    HeadMaterial:SetTextureParameterValue("BaseTexture", Image)
  end
  self.LoadCount = self.LoadCount + 1
  self:TryLoadFinish()
end

function c_UMG_GetPreciousItemTip:OnElementLoadedFinish(Image)
  local ElementImage = self.WidgetBP and self.WidgetBP.Image_element
  if Image and ElementImage then
    ElementImage:SetBrushFromTexture(Image)
  end
  self.LoadCount = self.LoadCount + 1
  self:TryLoadFinish()
end

function c_UMG_GetPreciousItemTip:OnItemLoadedFinish(Image)
  local ImageItem = self.WidgetBP and self.WidgetBP.Image_Item
  local HeadMaterial = ImageItem and ImageItem:GetDynamicMaterial()
  if Image and HeadMaterial then
    HeadMaterial:SetTextureParameterValue("BaseTexture", Image)
  end
  self.LoadCount = self.LoadCount + 1
  self:TryLoadFinish()
end

function c_UMG_GetPreciousItemTip:TryLoadFinish()
  if self.LoadCount == self.LoadCountMax then
    self.GetPreciousItemTipSystem:OnLoadDataFinished()
    self.LoadCount = 0
  end
end

function c_UMG_GetPreciousItemTip:OnShow()
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  self:OnInputDeviceChanged(CurInputDeviceType)
  self.ParentSubModule:DisableHudSFT(self.WidgetName)
end

function c_UMG_GetPreciousItemTip:OnHidden()
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
  self.ParentSubModule:ResetHudSFT(self.WidgetName)
end

function c_UMG_GetPreciousItemTip:OnInterfaceDetail()
  if self.Info.Type == self.ParentSubModule.SubModuleConfig.PreciousItemType.Character then
    local Character = tonumber(self.Info.ItemID)
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {CharacterID = Character}, "Server")
  elseif self.Info.Type == self.ParentSubModule.SubModuleConfig.PreciousItemType.VehicleUnlock then
    local VehicleSkinInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, self.Info.VehicleSkinID)
    if not VehicleSkinInfo then
      _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip:OnInterfaceDetail P_VehicleSkinTable row is nil, SkinID=%s", tostring(self.Info.VehicleSkinID))
      return
    end
    local ActiveParams = {
      OpenReason = _SP.DataManager.DataEnumTypeConfig.VehicleOpenReason.Skin,
      TabID = 3,
      VehicleType = VehicleSkinInfo.VehicleType,
      VehicleSkinID = self.Info.VehicleSkinID
    }
    self.ViewModel:CloseWidget(self.WidgetName)
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchGroupByUserOperation("VehicleUI", ActiveParams, "VehicleUI")
  end
end

function c_UMG_GetPreciousItemTip:BindEvent_Button_Item_OnClicked()
  self:OnInterfaceDetail()
  self:StopAnimation("Hover")
  self:PlayAnimation("Pressed")
end

function c_UMG_GetPreciousItemTip:OnInputDeviceChanged(InputDeviceType)
  if 3 ~= InputDeviceType then
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_Text_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if 2 == InputDeviceType then
      self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001009)
    else
      self:SetWidgetLuaBindingValue("UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text", "<img id=\"H\"/>")
    end
  end
end

function c_UMG_GetPreciousItemTip:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View) then
    self:OnInterfaceDetail()
    return true
  end
  return false
end

function c_UMG_GetPreciousItemTip:RegisterRedDotNew(ItemID, itemWidget)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotNewRegisterId then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotNewRegisterId)
  end
  if itemWidget and itemWidget.UMG_Common_RedDot then
    self.RedDotNewRegisterId = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, itemWidget.UMG_Common_RedDot, ItemID)
    self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ObtainRareItem, ItemID, true)
  end
end

return c_UMG_GetPreciousItemTip
