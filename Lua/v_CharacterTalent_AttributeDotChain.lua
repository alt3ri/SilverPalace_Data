local v_CharacterTalent_AttributeDot = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_AttributeDot")
local v_CharacterTalent_AttributeDotChain = {}

function v_CharacterTalent_AttributeDotChain:OnConstruct(owner_controller)
  self._owner = owner_controller
  self._view_attr_dots = {}
end

function v_CharacterTalent_AttributeDotChain:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_AttributeDotChain:Attach: Parameter widget is nil !")
    return false
  end
  if nil ~= self._widget then
    _SP.Logger.LogWarn("v_CharacterTalent_AttributeDotChain:Attach: Already attached !")
    return false
  end
  self._widget = widget
  for index, view_attr_dot in ipairs(self._view_attr_dots) do
    local attr_dot_widget_name = "CharTal_AttrDot_" .. tostring(index)
    local attr_dot_widget = widget[attr_dot_widget_name]
    if nil ~= attr_dot_widget then
      view_attr_dot:Attach(attr_dot_widget, no_update)
    else
      _SP.Logger.LogError("v_CharacterTalent_AttributeDotChain:Attach: %s not found in UMG_CharacterTalent_SimpleList !", attr_dot_widget_name)
    end
    local attr_link_widget_name = "CharTalentSkill_Line_Short_" .. tostring(index)
    local attr_link_widget = widget[attr_link_widget_name]
    if nil ~= attr_link_widget then
      attr_link_widget:SetVisibility(view_attr_dot:GetNodeID() < 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_AttributeDotChain:Detach()
  if self._widget == nil then
    return false
  end
  for _, view_attr_dot in ipairs(self._view_attr_dots) do
    view_attr_dot:Detach()
  end
  self._widget = nil
  return true
end

function v_CharacterTalent_AttributeDotChain:Update()
  for _, view_attr_dot in ipairs(self._view_attr_dots) do
    view_attr_dot:Update()
  end
  local character_data = self._owner:GetCurrentCharacterData()
  local data_system = self._owner:GetSubModuleSystem("Data")
  if self._widget ~= nil and nil ~= character_data and nil ~= data_system then
    for index = 1, 2 do
      local view_attr_dot = self._view_attr_dots[index + 1]
      if nil ~= view_attr_dot then
        local attr_link_widget_name = "CharTalentSkill_Line_Short_" .. tostring(index)
        local attr_link_widget = self._widget[attr_link_widget_name]
        if nil ~= attr_link_widget then
          attr_link_widget.SW_State:SetActiveWidgetIndex(data_system:IsNodeUnlock(character_data, view_attr_dot:GetNodeID()) and 1 or 0)
        end
      end
    end
  end
end

function v_CharacterTalent_AttributeDotChain:SetNodeIDList(node_id_list, no_update)
  if type(node_id_list) ~= "table" then
    _SP.Logger.LogWarn("v_CharacterTalent_AttributeDotChain:SetNodeIDList: Invalid parameter node_id_list = %s", tostring(node_id_list))
    return false
  end
  for index = 1, #node_id_list do
    local view_attr_dot = self._view_attr_dots[index]
    if nil == view_attr_dot then
      view_attr_dot = v_CharacterTalent_AttributeDot.New(self._owner)
      self._view_attr_dots[index] = view_attr_dot
      if nil ~= self._widget then
        local attr_dot_widget_name = "CharTal_AttrDot_" .. tostring(index)
        local attr_dot_widget = self._widget[attr_dot_widget_name]
        if nil ~= attr_dot_widget then
          view_attr_dot:Attach(attr_dot_widget, true)
        else
          _SP.Logger.LogError("v_CharacterTalent_AttributeDotChain:SetNodeIDList: %s not found in UMG_CharacterTalent_SimpleList !", attr_dot_widget_name)
        end
        local attr_link_widget_name = "CharTalentSkill_Line_Short_" .. tostring(index)
        local attr_link_widget = self._widget[attr_link_widget_name]
        if nil ~= attr_link_widget then
          attr_link_widget:SetVisibility(node_id_list[index] < 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
        end
      end
    end
    view_attr_dot:SetNodeID(node_id_list[index], no_update)
  end
  for index = #node_id_list + 1, #self._view_attr_dots do
    if nil ~= self._widget then
      self._view_attr_dots[index]:Detach()
    end
    self._view_attr_dots[index] = nil
  end
  return true
end

return v_CharacterTalent_AttributeDotChain
