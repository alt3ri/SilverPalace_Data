local v_CharacterTalent_SkillNodeWithLevel = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_SkillNodeWithLevel")
local v_CharacterTalent_AttributeNode = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_AttributeNode")
local v_CharacterTalent_TrainingChainLink = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_TrainingChainLink")
local v_CharacterTalent_TrainingChain = {}

function v_CharacterTalent_TrainingChain:OnConstruct(owner_controller, index)
  self._owner = owner_controller
  self._index = index
  self._view_skill_node = v_CharacterTalent_SkillNodeWithLevel.New(owner_controller)
  self._view_attr_nodes = {}
  self._view_chain_links = {}
end

function v_CharacterTalent_TrainingChain:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_TrainingChain:Attach: Parameter widget is nil !")
    return false
  end
  widget:PlayAnimation(widget.Common_In)
  self._widget = widget
  self._view_skill_node:Attach(widget.CharTal_Skill, no_update)
  for index, view_attr_node in ipairs(self._view_attr_nodes) do
    local attr_node_widget_name = "CharTal_AttrItem_" .. tostring(index)
    local attr_node_widget = self._widget[attr_node_widget_name]
    if nil ~= attr_node_widget then
      view_attr_node:Attach(attr_node_widget, no_update)
    else
      _SP.Logger.LogError("v_CharacterTalent_TrainingChain:Attach: %s not found in UMG_CharacterTalent_FullList !", attr_node_widget_name)
    end
  end
  for index, view_chain_link in ipairs(self._view_chain_links) do
    local chain_link_widget_name = "CharTal_Line_" .. tostring(index)
    local chain_link_widget = self._widget[chain_link_widget_name]
    if nil ~= chain_link_widget then
      view_chain_link:Attach(chain_link_widget, no_update)
      view_chain_link:SetOwnerNode(self:_GetChainLinkOwnerNode(index), self:_GetChainLinkTargetNode(index))
    else
      _SP.Logger.LogError("v_CharacterTalent_TrainingChain:Attach: %s not found in UMG_CharacterTalent_FullList !", chain_link_widget_name)
    end
  end
  return true
end

function v_CharacterTalent_TrainingChain:Detach()
  if self._widget == nil then
    return false
  end
  self._view_skill_node:Detach()
  for _, view_attr_node in ipairs(self._view_attr_nodes) do
    view_attr_node:Detach()
  end
  for _, view_chain_link in ipairs(self._view_chain_links) do
    view_chain_link:Detach()
  end
  self._widget = nil
  return true
end

function v_CharacterTalent_TrainingChain:Update()
  self._view_skill_node:Update()
  for _, view_attr_node in ipairs(self._view_attr_nodes) do
    view_attr_node:Update()
  end
  for _, view_chain_link in ipairs(self._view_chain_links) do
    view_chain_link:Update()
  end
end

function v_CharacterTalent_TrainingChain:GetWidget()
  return self._widget
end

function v_CharacterTalent_TrainingChain:GetIndex()
  return self._index
end

function v_CharacterTalent_TrainingChain:GetNode(index)
  if index == #self._view_attr_nodes + 1 then
    return self._view_skill_node
  end
  return self._view_attr_nodes[index]
end

function v_CharacterTalent_TrainingChain:SetNodeInfo(skill_node_id, attr_node_id_list, no_update)
  if type(skill_node_id) ~= "number" then
    _SP.Logger.LogWarn("v_CharacterTalent_TrainingChain:SetNodeInfo: Invalid parameter skill_node_id = %s", tostring(skill_node_id))
    return false
  end
  if type(attr_node_id_list) ~= "table" then
    _SP.Logger.LogWarn("v_CharacterTalent_TrainingChain:SetNodeInfo: Invalid parameter attr_node_id_list = %s", tostring(attr_node_id_list))
    return false
  end
  self._view_skill_node:SetNodeID(skill_node_id, no_update)
  for index = 1, #attr_node_id_list do
    local view_attr_node = self._view_attr_nodes[index]
    if nil == view_attr_node then
      view_attr_node = v_CharacterTalent_AttributeNode.New(self._owner)
      self._view_attr_nodes[index] = view_attr_node
      if nil ~= self._widget then
        local attr_node_widget_name = "CharTal_AttrItem_" .. tostring(index)
        local attr_node_widget = self._widget[attr_node_widget_name]
        if nil ~= attr_node_widget then
          view_attr_node:Attach(attr_node_widget, true)
        else
          _SP.Logger.LogError("v_CharacterTalent_TrainingChain:SetNodeInfo: %s not found in UMG_CharacterTalent_FullList !", attr_node_widget_name)
        end
      end
    end
    view_attr_node:SetNodeID(attr_node_id_list[index], no_update)
    local view_chain_link = self._view_chain_links[index]
    if nil == view_chain_link then
      view_chain_link = v_CharacterTalent_TrainingChainLink.New(self._owner)
      self._view_chain_links[index] = view_chain_link
      if nil ~= self._widget then
        local chain_link_widget_name = "CharTal_Line_" .. tostring(index)
        local chain_link_widget = self._widget[chain_link_widget_name]
        if nil ~= chain_link_widget then
          view_chain_link:Attach(chain_link_widget)
          view_chain_link:SetOwnerNode(self:_GetChainLinkOwnerNode(index), self:_GetChainLinkTargetNode(index))
        else
          _SP.Logger.LogError("v_CharacterTalent_TrainingChain:SetNodeInfo: %s not found in UMG_CharacterTalent_FullList !", chain_link_widget_name)
        end
      end
    end
  end
  for index = #attr_node_id_list + 1, #self._view_attr_nodes do
    if nil ~= self._widget then
      self._view_attr_nodes[index]:Detach()
    end
    self._view_attr_nodes[index] = nil
  end
  for index = #attr_node_id_list + 1, #self._view_chain_links do
    if nil ~= self._widget then
      self._view_chain_links[index]:Detach()
    end
    self._view_chain_links[index] = nil
  end
  return true
end

function v_CharacterTalent_TrainingChain:UpdateSelected()
  self._view_skill_node:UpdateSelected()
  for _, view_attr_node in ipairs(self._view_attr_nodes) do
    view_attr_node:UpdateSelected()
  end
end

function v_CharacterTalent_TrainingChain:UpdateHint()
  self._view_skill_node:UpdateHint()
  for _, view_attr_node in ipairs(self._view_attr_nodes) do
    view_attr_node:UpdateHint()
  end
end

function v_CharacterTalent_TrainingChain:PlayLinkUnlockAnimation(index)
  local view_chain_link = self._view_chain_links[index]
  if nil ~= view_chain_link then
    return view_chain_link:PlayUnlockAnimation()
  else
    _SP.Logger.LogWarn("v_CharacterTalent_TrainingChain:PlayLinkUnlockAnimation: Chain link not found by index = %s", tostring(index))
    return false
  end
end

function v_CharacterTalent_TrainingChain:PlayNodeUnlockAnimation(index)
  if index == #self._view_attr_nodes + 1 then
    return self._view_skill_node:PlayUnlockAnimation()
  end
  local view_attr_node = self._view_attr_nodes[index]
  if nil ~= view_attr_node then
    return view_attr_node:PlayUnlockAnimation()
  else
    _SP.Logger.LogWarn("v_CharacterTalent_TrainingChain:PlayNodeUnlockAnimation: Attribute node not found by index = %s", tostring(index))
  end
  return false
end

function v_CharacterTalent_TrainingChain:PlayNodeUpgradeAnimation(index)
  if index == #self._view_attr_nodes + 1 then
    return self._view_skill_node:PlayUpgradeAnimation()
  end
  return false
end

function v_CharacterTalent_TrainingChain:_GetChainLinkOwnerNode(index)
  return self._view_attr_nodes[index + 1] or self._view_skill_node
end

function v_CharacterTalent_TrainingChain:_GetChainLinkTargetNode(index)
  return self._view_attr_nodes[index]
end

return v_CharacterTalent_TrainingChain
