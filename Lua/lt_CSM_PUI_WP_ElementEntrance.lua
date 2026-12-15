local lt_CSM_PUI_WP_ElementEntrance = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function lt_CSM_PUI_WP_ElementEntrance:OnConstruct_Extend(TeamSystem, InputPromptTransID)
  self.TeamSystem = TeamSystem
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("lt_CSM_PUI_WP_ElementEntrance : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("lt_CSM_PUI_WP_ElementEntrance : PlayerDetailSystem is nil")
    return
  end
  self.UniFallViewListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Element.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.BtnOnClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_Click.OnClicked, self, self.Btn_OnClicked)
  self.IconLoader = _SP.UIManager:CreateIconLoader("lt_CSM_PUI_WP_ElementEntrance")
end

function lt_CSM_PUI_WP_ElementEntrance:OnDestruct_Extend()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewListHandle)
  if self.BtnOnClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnOnClickedHandle)
    self.BtnOnClickedHandle = nil
  end
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function lt_CSM_PUI_WP_ElementEntrance:OnTeamDataChanged(newTeamData)
  self.TeamData = newTeamData
  self:RefreshTeamInfo()
end

function lt_CSM_PUI_WP_ElementEntrance:RefreshTeamInfo()
  local TeamInfo = self.TeamData
  if not TeamInfo then
    self.WidgetBP.UniFallView_Element:BP_SetListItems(0)
    return
  end
  local bIsEmpty = true
  self.CharacterIDs = {}
  for i = 1, 4 do
    if TeamInfo[i] and 0 ~= TeamInfo[i] then
      bIsEmpty = false
      self.CharacterIDs[#self.CharacterIDs + 1] = TeamInfo[i]
    end
  end
  if bIsEmpty then
    self.ElementTable = {}
    self.WidgetBP.UniFallView_Element:BP_SetListItems(0)
  else
    local TempElement = {}
    local ElementEnum = _SP.DeepCopyTable(_SP.DataManager.DataEnumTypeConfig.ElementType, {})
    for _, v in pairs(ElementEnum) do
      TempElement[v] = {Num = 0, Priority = v}
    end
    for _, InstID in pairs(self.CharacterIDs) do
      local RoleInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(InstID)
      if RoleInfo then
        local ElementType = RoleInfo.Element_Type
        if TempElement[ElementType] then
          TempElement[ElementType].Num = TempElement[ElementType].Num + 1
        else
          _SP.Logger.LogWarn("lt_CSM_PUI_WP_ElementEntrance :  CharacterIDs is error")
        end
      else
        _SP.Logger.LogWarn("lt_CSM_PUI_WP_ElementEntrance :  RoleInfo is nil")
      end
    end
    local ElementTable = {}
    for k, v in pairs(TempElement) do
      if v.Num > 0 then
        ElementTable[#ElementTable + 1] = v
      end
    end
    table.sort(ElementTable, function(a, b)
      return a.Priority < b.Priority
    end)
    self.ElementTable = self.ElementTable or {}
    local bDifferent = #self.ElementTable ~= #ElementTable
    for k, v in ipairs(ElementTable) do
      local CurElement = self.ElementTable[k]
      if not CurElement or CurElement.Priority ~= v.Priority then
        bDifferent = true
        break
      end
    end
    if bDifferent then
      self.ElementTable = ElementTable
      self.WidgetBP.UniFallView_Element:BP_ResetItems(#self.ElementTable)
    end
  end
end

function lt_CSM_PUI_WP_ElementEntrance:OnEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local Info = self.ElementTable[TableIndex]
  if Info.Priority > 0 then
    local ElementConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, Info.Priority)
    if ElementConfig then
      Widget.Text_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
      if ElementConfig.ElementIconColor then
        self.IconLoader:LoadIcon(ElementConfig.ElementIconColor, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_Element, TableIndex, "Icon_Element")
      end
    end
  elseif 0 == Info.Priority then
    local LinearColor = _SP.UIUtil.HexToFLinearColor("#FFFFFFFF")
    Widget.Icon_Element:SetColorAndOpacity(LinearColor)
    Widget.Text_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
    local TempPath = "/Game/UI/Common/Atlas/Icon/Character/CharacterElement/icon_character_element_Silver.icon_character_element_Silver"
    self.IconLoader:LoadIcon(TempPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_Element, TableIndex, "Icon_Element")
  end
  local LevelStrMap = {
    [0] = "I",
    [1] = "I",
    [2] = "III",
    [3] = "V",
    [4] = "V"
  }
  local LevelStr = LevelStrMap[Info.Num] or "I"
  Widget.Text_Level:SetText(LevelStr)
end

function lt_CSM_PUI_WP_ElementEntrance:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function lt_CSM_PUI_WP_ElementEntrance:Btn_OnClicked()
  if self.TeamSystem then
    self.TeamSystem:SaveTeamData(function()
      self:CallBack_ShowElementAbnormal()
    end)
  else
    self:CallBack_ShowElementAbnormal()
  end
end

function lt_CSM_PUI_WP_ElementEntrance:CallBack_ShowElementAbnormal()
  _SP.SystemFunctionController:SwitchMutexGroup("ElementAbnormalShow", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenElementAbnormal", self.CharacterIDs, false)
end

return lt_CSM_PUI_WP_ElementEntrance
