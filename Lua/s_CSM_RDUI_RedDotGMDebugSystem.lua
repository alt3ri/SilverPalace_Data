local s_CSM_RDUI_RedDotGMDebugSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RDUI_RedDotGMDebugSystem:OnConstruct()
end

function s_CSM_RDUI_RedDotGMDebugSystem:OnInitialize()
  self:ResetAllDebugShowType()
  self.DebugCategory = "RedDotNodeDebug"
  self.bCheckBoxNeedUpdate = true
  self.bDebugNodeFilter = false
  self.SelectRedDotEnumMap = {}
  self.CurrentSelectRedDotEnumStr = ""
  self.CurrentSelectRedDotClientConfigId = nil
  self.RedDotWidgetRegisterSystem = self:GetSubModuleOtherSystem("RedDotWidgetRegisterSystem")
end

function s_CSM_RDUI_RedDotGMDebugSystem:OnUnInitialize()
end

function s_CSM_RDUI_RedDotGMDebugSystem:UpdateDebugInfoCheckBox()
  if not self.bCheckBoxNeedUpdate then
    return
  end
  for DebugShowType, DebugInfo in pairs(self.DebugShowType) do
  end
  self.bCheckBoxNeedUpdate = false
end

function s_CSM_RDUI_RedDotGMDebugSystem:UpdateGMButton()
end

function s_CSM_RDUI_RedDotGMDebugSystem:SwitchDebugInfo(bEnable)
  self:SwitchDebugInfoShowType("NormalDebugInfo", bEnable)
end

function s_CSM_RDUI_RedDotGMDebugSystem:SwitchServerDebugInfo(bEnable)
  self:SwitchDebugInfoShowType("ServerDebugInfo", bEnable)
end

function s_CSM_RDUI_RedDotGMDebugSystem:SwitchWidgetDebugInfo(bEnable)
  self:SwitchDebugInfoShowType("WidgetDebugInfo", bEnable)
end

function s_CSM_RDUI_RedDotGMDebugSystem:ResetAllDebugShowType()
  self.DebugShowType = {
    NormalDebugInfo = {
      bEnable = false,
      SwitchFuncName = "SwitchDebugInfo",
      FriendlyName = "NodeDebug"
    },
    ServerDebugInfo = {
      bEnable = false,
      SwitchFuncName = "SwitchServerDebugInfo",
      FriendlyName = "ServerDebug"
    },
    WidgetDebugInfo = {
      bEnable = false,
      SwitchFuncName = "SwitchWidgetDebugInfo",
      FriendlyName = "WidgetDebug"
    }
  }
end

function s_CSM_RDUI_RedDotGMDebugSystem:IsDebugShowTypeEnable(DebugShowType)
  return self.DebugShowType[DebugShowType] and self.DebugShowType[DebugShowType].bEnable or false
end

function s_CSM_RDUI_RedDotGMDebugSystem:SwitchDebugInfoShowType(DebugShowType, bEnable)
  bEnable = bEnable or false
  if self.DebugShowType[DebugShowType].bEnable == bEnable then
    return
  end
  self:ResetAllDebugShowType()
  self.DebugShowType[DebugShowType].bEnable = bEnable
  self.bCheckBoxNeedUpdate = true
end

function s_CSM_RDUI_RedDotGMDebugSystem:EnableRedDotLog(bEnable)
  _SP.UIManager.UIRedDotManager.bEnableLog = bEnable
end

function s_CSM_RDUI_RedDotGMDebugSystem:SetDebugNodeFilterEnable(bEnable)
  self.bDebugNodeFilter = bEnable
end

function s_CSM_RDUI_RedDotGMDebugSystem:OnCoreTick()
end

function s_CSM_RDUI_RedDotGMDebugSystem:UpdateGMDebugInfo()
  local bDefaultDebugInfoShow = self:IsDebugShowTypeEnable("NormalDebugInfo")
  local bServerDebugInfoShow = self:IsDebugShowTypeEnable("ServerDebugInfo")
  local bWidgetDebugInfoShow = self:IsDebugShowTypeEnable("WidgetDebugInfo")
  if not bDefaultDebugInfoShow and not bServerDebugInfoShow and not bWidgetDebugInfoShow then
    self:ClearGMDebugInfo()
    return
  end
  if bDefaultDebugInfoShow then
    local DebugNameInfos = _SP.UIManager.UIRedDotManager:GetGMDebugInfo()
    local CurrentRedDotActiveInfo = "\229\189\147\229\137\141\231\130\185\228\186\174\231\154\132\231\186\162\231\130\185\233\128\187\232\190\145\232\138\130\231\130\185\n"
    for GroupIndex, NameList in pairs(DebugNameInfos) do
      local CurrentGroupInfo = ""
      CurrentGroupInfo = CurrentGroupInfo .. "---------------------------------------------" .. "\n"
      CurrentGroupInfo = CurrentGroupInfo .. "\231\169\191\233\128\143\229\177\130\231\186\167\231\187\132 " .. GroupIndex .. "\n"
      local bFilterValid = false
      for NameIndex, Name in pairs(NameList) do
        if self.bDebugNodeFilter and string.find(Name, self.CurrentSelectRedDotEnumStr) then
          bFilterValid = true
        end
        CurrentGroupInfo = CurrentGroupInfo .. Name .. [[


]]
      end
      if not self.bDebugNodeFilter or bFilterValid then
        CurrentRedDotActiveInfo = CurrentRedDotActiveInfo .. CurrentGroupInfo
      end
    end
  end
  if bServerDebugInfoShow then
    local CurrentRedDotServerDataInfo = ""
    local ServerDataDebugInfos = _SP.UIManager.UIRedDotManager:GetGMServerDataDebugInfo()
    CurrentRedDotServerDataInfo = "\n\n\230\156\141\229\138\161\229\153\168\229\142\134\229\143\178\228\184\139\229\143\145\230\149\176\230\141\174\n"
    for RedDotConfigId, InfoStr in pairs(ServerDataDebugInfos) do
      local bFilterValid = false
      if self.bDebugNodeFilter and string.find(InfoStr, self.CurrentSelectRedDotEnumStr) then
        bFilterValid = true
      end
      if not self.bDebugNodeFilter or bFilterValid then
        CurrentRedDotServerDataInfo = CurrentRedDotServerDataInfo .. "---------------------------------------------" .. "\n"
        CurrentRedDotServerDataInfo = CurrentRedDotServerDataInfo .. InfoStr .. "\n"
      end
    end
  end
  if bWidgetDebugInfoShow and self.RedDotWidgetRegisterSystem then
    local CurrentRedDotWidgetInfo = ""
    _SP.UIManager.UIRedDotManager:UpdateEnumDebugMap()
    local EnumKeyNameMap = _SP.UIManager.UIRedDotManager.EnumKeyNameMap or {}
    CurrentRedDotWidgetInfo = CurrentRedDotWidgetInfo .. "\n\n\229\183\178\231\187\145\229\174\154\230\142\167\228\187\182\231\154\132\231\186\162\231\130\185\233\128\187\232\190\145\232\138\130\231\130\185\n"
    for _, Node in pairs(_SP.UIManager.UIRedDotManager.NodeMap) do
      local StyleChangeId = Node.StyleChangeId
      local InfoStr = "---------------------------------------------\n\232\138\130\231\130\185\230\158\154\228\184\190:" .. Node.NodeEnum
      local NodeEnumName = EnumKeyNameMap[Node.NodeEnum] or "InvalidNodeEnum"
      local bFilterValid = false
      if self.bDebugNodeFilter and string.find(NodeEnumName, self.CurrentSelectRedDotEnumStr) then
        bFilterValid = true
      end
      if self.bDebugNodeFilter and not bFilterValid then
      elseif Node.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Dynamic then
        InfoStr = InfoStr .. " \231\177\187\229\158\139:\229\138\168\230\128\129 \230\158\154\228\184\190\229\144\141\231\167\176:" .. NodeEnumName
        for DynamicID, DynamicInfo in pairs(Node.DynamicIdInContainer) do
          StyleChangeId = DynamicInfo.StyleChangeId
          if self.RedDotWidgetRegisterSystem:IsRedDotNodeWidgetRegistered(StyleChangeId) then
            local LogicRegisterIdList = self.RedDotWidgetRegisterSystem:GetLogicWidgetRegisterIdListByStyleChangeId(StyleChangeId)
            for LogicWidgetRegisterId, _ in pairs(LogicRegisterIdList) do
              local WidgetName = self.RedDotWidgetRegisterSystem:GetRegisterWidgetNameByLogicWidgetRegisterId(LogicWidgetRegisterId)
              CurrentRedDotWidgetInfo = CurrentRedDotWidgetInfo .. InfoStr .. " \229\138\168\230\128\129Id : " .. DynamicID .. " \230\142\167\228\187\182\229\144\141\231\167\176:" .. WidgetName .. "\n"
            end
          end
        end
      elseif Node.NodeType == _SP.DataManager.DataEnumTypeConfig.RedDotNodeType.Static then
        InfoStr = InfoStr .. " \231\177\187\229\158\139:\233\157\153\230\128\129 \230\158\154\228\184\190\229\144\141\231\167\176:" .. NodeEnumName
        if self.RedDotWidgetRegisterSystem:IsRedDotNodeWidgetRegistered(StyleChangeId) then
          local LogicRegisterIdList = self.RedDotWidgetRegisterSystem:GetLogicWidgetRegisterIdListByStyleChangeId(StyleChangeId)
          for LogicWidgetRegisterId, _ in pairs(LogicRegisterIdList) do
            local WidgetName = self.RedDotWidgetRegisterSystem:GetRegisterWidgetNameByLogicWidgetRegisterId(LogicWidgetRegisterId)
            CurrentRedDotWidgetInfo = CurrentRedDotWidgetInfo .. InfoStr .. " \230\142\167\228\187\182\229\144\141\231\167\176:" .. WidgetName .. "\n"
          end
        end
      end
    end
  end
end

function s_CSM_RDUI_RedDotGMDebugSystem:ClearGMDebugInfo()
end

function s_CSM_RDUI_RedDotGMDebugSystem:GM_SelectRedDotEnum(RedDotEnumStr, DynamicId)
  local RedDotClientConfigId = self.SelectRedDotEnumMap[RedDotEnumStr]
  local SplitStrArr = _SP.SPUtil.split(RedDotEnumStr, ":", true)
  self.CurrentSelectRedDotEnumStr = SplitStrArr[1] or ""
  self.CurrentSelectRedDotClientConfigId = RedDotClientConfigId
  self.CurrentSelectRedDotDynamicId = tonumber(DynamicId) or nil
end

function s_CSM_RDUI_RedDotGMDebugSystem:GM_DisableRedDotEnum(RedDotEnumStr, DynamicId)
  if not self.CurrentSelectRedDotClientConfigId then
    return
  end
  local DynamicID = self.CurrentSelectRedDotDynamicId
  _SP.UIManager.UIRedDotManager:DisableRedDot(self.CurrentSelectRedDotClientConfigId, DynamicID)
end

function s_CSM_RDUI_RedDotGMDebugSystem:GM_RestoreDisabledRedDotEnum(RedDotEnumStr, DynamicId)
  if not self.CurrentSelectRedDotClientConfigId then
    return
  end
  _SP.UIManager.UIRedDotManager:RestoreDisabledRedDot(self.CurrentSelectRedDotClientConfigId, self.CurrentSelectRedDotDynamicId)
end

function s_CSM_RDUI_RedDotGMDebugSystem:GM_SetRedDotActive()
  if not self.CurrentSelectRedDotClientConfigId then
    return
  end
  local DynamicID = self.CurrentSelectRedDotDynamicId
  _SP.UIManager.UIRedDotManager:SetRedDotActive(self.CurrentSelectRedDotClientConfigId, DynamicID, true, "GM_SetRedDotActive")
end

function s_CSM_RDUI_RedDotGMDebugSystem:GM_SetRedDotDeActive()
  if not self.CurrentSelectRedDotClientConfigId then
    return
  end
  local DynamicID = self.CurrentSelectRedDotDynamicId
  _SP.UIManager.UIRedDotManager:SetRedDotActive(self.CurrentSelectRedDotClientConfigId, DynamicID, false, "GM_SetRedDotDeActive")
end

return s_CSM_RDUI_RedDotGMDebugSystem
