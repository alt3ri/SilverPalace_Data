local c_UMG_DungeonTestUI_CharacterSlot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicListControllerBase)

function c_UMG_DungeonTestUI_CharacterSlot:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_HeadIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_DungeonTestUI_CharacterSlot:OnEntryWidgetInitialized(index, widget)
  local parent_controller = self:GetParentController()
  if nil == parent_controller then
    _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterHeadIcon:OnEntryWidgetInitialized: Parent controller not found (index = %s)", tostring(index))
    return
  end
  if nil == self._text_changed_bind_id then
    self._text_changed_bind_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.InputBox_Level.EditableText.OnTextChanged, self, self._OnLevelChanged)
  end
  if nil == self._text_committed_bind_id then
    self._text_committed_bind_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.InputBox_Level.EditableText.OnTextCommitted, self, self._OnLevelChanged)
  end
  if nil == self._constellation_text_changed_bind_id then
    self._constellation_text_changed_bind_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.InputBox_Constellation.EditableText.OnTextChanged, self, self._OnConstellationChanged)
  end
  if nil == self._constellation_text_committed_bind_id then
    self._constellation_text_committed_bind_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.InputBox_Constellation.EditableText.OnTextCommitted, self, self._OnConstellationChanged)
  end
  self:SetSlotData(parent_controller:GetTeamMember(index + 1))
end

function c_UMG_DungeonTestUI_CharacterSlot:OnShow()
end

function c_UMG_DungeonTestUI_CharacterSlot:OnHidden()
end

function c_UMG_DungeonTestUI_CharacterSlot:OnEntryWidgetReleased(index, widget)
  if self._text_changed_bind_id ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._text_changed_bind_id)
    self._text_changed_bind_id = nil
  end
  if nil ~= self._text_committed_bind_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._text_committed_bind_id)
    self._text_committed_bind_id = nil
  end
  if nil ~= self._constellation_text_changed_bind_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._constellation_text_changed_bind_id)
    self._constellation_text_changed_bind_id = nil
  end
  if nil ~= self._constellation_text_committed_bind_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._constellation_text_committed_bind_id)
    self._constellation_text_committed_bind_id = nil
  end
end

function c_UMG_DungeonTestUI_CharacterSlot:OnUnInitialize()
end

function c_UMG_DungeonTestUI_CharacterSlot:BindEvent_Btn_ClickArea_OnClicked()
  if self._slot_data == nil or 0 == self._slot_data.character_id then
    return
  end
  local parent_controller = self:GetParentController()
  if nil == parent_controller then
    return
  end
  parent_controller:RemoveTeamMember(self._slot_data.character_id)
end

function c_UMG_DungeonTestUI_CharacterSlot:_OnLevelChanged(delegate_id, text)
  if self._slot_data ~= nil then
    self._slot_data.level = tonumber(self.WidgetBP.InputBox_Level.EditableText:GetText()) or 1
  end
end

function c_UMG_DungeonTestUI_CharacterSlot:_OnConstellationChanged(delegate_id, text)
  if self._slot_data ~= nil then
    self._slot_data.constellation = tostring(self.WidgetBP.InputBox_Constellation.EditableText:GetText())
  end
end

function c_UMG_DungeonTestUI_CharacterSlot:_OnHeadIconLoaded(icon_texture)
  local material = self.WidgetBP.Img_HeadIcon:GetDynamicMaterial()
  if nil == material then
    return
  end
  material:SetTextureParameterValue("BaseTexture", icon_texture)
end

function c_UMG_DungeonTestUI_CharacterSlot:_CancelHeadIconLoad()
  self:CancelLoadIcon(self, self._OnHeadIconLoaded)
  local material = self.WidgetBP.Img_HeadIcon:GetDynamicMaterial()
  if nil == material then
    return
  end
  material:SetTextureParameterValue("BaseTexture", nil)
end

function c_UMG_DungeonTestUI_CharacterSlot:GetSlotData()
  return self._slot_data
end

function c_UMG_DungeonTestUI_CharacterSlot:SetSlotData(slot_data)
  self._slot_data = slot_data
  self:Update()
end

function c_UMG_DungeonTestUI_CharacterSlot:Update()
  if self._slot_data == nil then
    self:_CancelHeadIconLoad()
    self:SetWidgetLuaBindingValue("Img_HeadIcon_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_Decrease_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local character_client_cfg
  if 0 ~= self._slot_data.character_id then
    character_client_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, self._slot_data.character_id) or nil
    if nil == character_client_cfg then
      character_client_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, 1001)
    end
  end
  local head_icon_path = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(self._character_id)
  if nil ~= head_icon_path then
    self:LoadIcon(head_icon_path, self, self._OnHeadIconLoaded)
  else
    self:_CancelHeadIconLoad()
  end
  local level = self._slot_data.level
  self.WidgetBP.InputBox_Level.EditableText:SetText(type(level) == "number" and tostring(math.tointeger(level) or level) or "1")
  self.WidgetBP.InputBox_Constellation.EditableText:SetText(tostring(self._slot_data.constellation or 0))
  self:SetWidgetLuaBindingValue("Img_HeadIcon_Visibility", 0 ~= self._slot_data.character_id and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Img_Decrease_Visibility", 0 ~= self._slot_data.character_id and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

return c_UMG_DungeonTestUI_CharacterSlot
