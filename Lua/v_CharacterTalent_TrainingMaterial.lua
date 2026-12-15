local v_CharacterTalent_TrainingMaterial = {}

function v_CharacterTalent_TrainingMaterial:OnConstruct(owner_controller, index)
  self._owner = owner_controller
  self._index = index
end

function v_CharacterTalent_TrainingMaterial:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_TrainingMaterial:Attach: Parameter widget is nil !")
    return false
  end
  self._widget = widget
  if nil ~= widget.Btn_ClickArea then
    if nil ~= self._click_delegate_id then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
      self._click_delegate_id = nil
    end
    self._click_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_ClickArea.OnClicked, self, self._OnBtnClicked)
  else
    _SP.Logger.LogError("v_CharacterTalent_TrainingMaterial:Attach: Btn_ClickArea not found in UMG_Common_Item_Medium")
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_TrainingMaterial:Detach()
  if self._widget == nil then
    return false
  end
  if nil ~= self._click_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
    self._click_delegate_id = nil
  end
  if nil ~= self._show_item_delegate_id then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self._show_item_delegate_id)
    self._show_item_delegate_id = nil
  end
  self._widget = nil
  return true
end

function v_CharacterTalent_TrainingMaterial:Update()
  if self._widget == nil then
    return
  end
  if nil ~= self._show_item_delegate_id then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self._show_item_delegate_id)
    self._show_item_delegate_id = nil
  end
  if nil ~= self._material_data then
    local text
    if self._material_data.cost_count <= self._material_data.current_count then
      text = string.format("%d/%d", self._material_data.current_count, self._material_data.cost_count)
    else
      text = string.format("<S_Red20>%d</>/%d", self._material_data.current_count, self._material_data.cost_count)
    end
    self._show_item_delegate_id = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self._owner.ControllerID, self._widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, self._material_data.id, text, nil, true)
  else
    self._show_item_delegate_id = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self._owner.ControllerID, self._widget, -1)
  end
end

function v_CharacterTalent_TrainingMaterial:GetWidget()
  return self._widget
end

function v_CharacterTalent_TrainingMaterial:SetMaterialData(material_data, no_update)
  self._material_data = material_data
  if not no_update then
    self:Update()
  end
end

function v_CharacterTalent_TrainingMaterial:_OnBtnClicked(delegate_id)
  _SP.AudioUtil.PlayAudioAt2DSync(14006)
  if self._material_data == nil then
    return
  end
  local data_system = self._owner:GetSubModuleSystem("Data")
  if nil == data_system then
    return
  end
  local character_data = self._owner:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  local node_id = nil ~= self._owner.GetCurrentNodeID and self._owner:GetCurrentNodeID() or nil
  if nil == node_id then
    return
  end
  local cost_item_list = data_system:GetNodeLevelUpCost(character_data, node_id)
  if nil == cost_item_list then
    return
  end
  local item_id_list = {}
  local current_index = 1
  for index, cost_item in ipairs(cost_item_list) do
    item_id_list[#item_id_list + 1] = cost_item.id
    if cost_item.id == self._material_data.id then
      current_index = index
    end
  end
  self._owner:GetTrainingModule():OnShowPropsTips({ItemListIds = item_id_list, CurClickIndex = current_index}, "v_CharacterTalent_TrainingMaterial")
end

return v_CharacterTalent_TrainingMaterial
