local lt_CSM_PUI_WP_TeamInfo = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function lt_CSM_PUI_WP_TeamInfo:OnConstruct_Extend()
  self.WPGemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.CharacterDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader("lt_CSM_PUI_WP_TeamInfo")
  self.MaxGemNumList = {
    3,
    1,
    1,
    1
  }
  self.GemClickBind = {}
end

function lt_CSM_PUI_WP_TeamInfo:OnDestruct_Extend()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for k, v in pairs(self.GemClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.GemClickBind = {}
end

function lt_CSM_PUI_WP_TeamInfo:InitTeamInfo(InitTeamInfo, InitTeamGemData, EntryID)
  if not (InitTeamInfo and InitTeamGemData) or not EntryID then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogWarn("lt_CSM_PUI_WP_TeamInfo:InitTeamInfo InitTeamGemData or EntryID is nil")
    return
  end
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.AllTeamGemData = InitTeamGemData
  self.EntryID = EntryID
  local Data = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.EntryID)
  if Data then
    local teamData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, Data.WantedPosterID)
    if teamData then
      self.MaxGemNumList = teamData.GemLimit
    end
  end
  for k, v in pairs(self.GemClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.GemClickBind = {}
  if InitTeamInfo[1] and 0 ~= InitTeamInfo[1] then
    local CharacterBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(InitTeamInfo[1])
    if CharacterBaseInfo then
      local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterCardIcon(CharacterBaseInfo.character_id)
      if HeadIconPath then
        self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Head)
      end
      self.WidgetBP.Img_Head:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP["Img_Deco_" .. 1]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetCharacterSlotState(1, true)
    else
      _SP.Logger.LogFormat("lt_CSM_PUI_WP_TeamInfo:InitTeamInfo CharacterBaseInfo is nil character index = %s", 1)
      self.WidgetBP.Img_Head:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP["Img_Deco_" .. 1]:SetVisibility(UE.ESlateVisibility.Collapsed)
      self:SetCharacterSlotState(1, false)
    end
  else
    self.WidgetBP.Img_Head:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP["Img_Deco_" .. 1]:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetCharacterSlotState(1, false)
  end
  for i = 2, #InitTeamInfo do
    if InitTeamInfo[i] and 0 ~= InitTeamInfo[i] then
      local headWidget = self.WidgetBP["Avatar_" .. i]
      local CharacterBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(InitTeamInfo[i])
      if CharacterBaseInfo then
        local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterTeamHeadIcon(CharacterBaseInfo.character_id)
        if HeadIconPath then
          self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMaterialIcon, headWidget.Img_Head, "BaseTexture")
        end
        self:SetCharacterHeadState(i, CharacterBaseInfo)
        self.WidgetBP["Avatar_" .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self.WidgetBP["Img_Deco_" .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetCharacterSlotState(i, true)
      else
        _SP.Logger.LogFormat("lt_CSM_PUI_WP_TeamInfo:InitTeamInfo CharacterBaseInfo is nil character index = %s", i)
        self.WidgetBP["Avatar_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
        self.WidgetBP["Img_Deco_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
        self:SetCharacterSlotState(i, false)
      end
    else
      self.WidgetBP["Avatar_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP["Img_Deco_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
      self:SetCharacterSlotState(i, false)
    end
  end
end

function lt_CSM_PUI_WP_TeamInfo:SetCharacterHeadState(characterIndex, characterBaseInfo)
  local headWidget = self.WidgetBP["Avatar_" .. characterIndex]
  if not headWidget then
    return
  end
  headWidget.Overlay_Main:SetVisibility(UE.ESlateVisibility.Collapsed)
  headWidget.Panel_Dot:SetVisibility(UE.ESlateVisibility.Collapsed)
  headWidget.UMG_WP_HilbertInputHint:SetVisibility(UE.ESlateVisibility.Collapsed)
  local CostInfo = self:GetCharacterActivatorCost(characterIndex, characterBaseInfo)
  if CostInfo then
    headWidget.Text_Cost:SetText(CostInfo.BaseCost + CostInfo.GemCost)
    headWidget.Text_Consume:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000304))
    headWidget.Panel_Cost:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    headWidget.Panel_Cost:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local Quality = 0
  if characterBaseInfo.Rare_Type ~= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
    Quality = 1
  end
  headWidget.WidgetSwitcher_Quality:SetActiveWidgetIndex(Quality)
end

function lt_CSM_PUI_WP_TeamInfo:SetCharacterSlotState(characterIndex, bShow)
  local curCharacterGemData = self.AllTeamGemData[characterIndex]
  local curCharacterSlotLimit = self.MaxGemNumList[characterIndex]
  if bShow then
    for slot = 1, 3 do
      local gemWidget = self.WidgetBP[table.concat({
        "Slot_",
        characterIndex,
        "_",
        slot
      })]
      gemWidget.Sw_Bg:SetActiveWidgetIndex(1 == characterIndex and 0 or 1)
      if slot <= curCharacterSlotLimit then
        gemWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        gemWidget.Img_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
        local curSlotGemID = curCharacterGemData[slot] and curCharacterGemData[slot].GemID or 0
        local curSlotGemLv = curCharacterGemData[slot] and curCharacterGemData[slot].Level or 1
        if 0 ~= curSlotGemID then
          gemWidget.Img_Activator:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          local curGemInfo = self.WPGemTable[curSlotGemID]
          if curGemInfo then
            self.IconLoader:LoadIcon(curGemInfo.GemIcon, self, self.OnLoadIcon, gemWidget.Img_Activator)
          end
          local bindIndex = characterIndex .. slot
          if self.GemClickBind[bindIndex] then
            _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GemClickBind[bindIndex])
          end
          self.GemClickBind[bindIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(gemWidget.Btn_ClickArea.OnClicked, self, self.OnClicked_GemDetail, curSlotGemID, curSlotGemLv)
        else
          gemWidget.Img_Activator:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      else
        gemWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  else
    for slot = 1, 3 do
      local gemWidget = self.WidgetBP[table.concat({
        "Slot_",
        characterIndex,
        "_",
        slot
      })]
      gemWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function lt_CSM_PUI_WP_TeamInfo:GetCharacterActivatorCost(characterIndex, characterBaseInfo)
  local ActivatorCost = {BaseCost = 0, GemCost = 0}
  local curCharacterGemData = self.AllTeamGemData[characterIndex]
  if curCharacterGemData then
    if not characterBaseInfo then
      ActivatorCost.BaseCost = 0
    else
      local curBaseCostInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPCharacterLiquidCost, characterBaseInfo.character_id)
      if not curBaseCostInfo then
        _SP.Logger.LogCfgError("C_WPCharacterLiquidCost", characterBaseInfo.character_id, nil, "lt_CSM_PUI_WP_TeamInfo:InitCharacterActivatorCost character_id=%s is nil in table C_WPCharacterLiquidCost!!!", tostring(characterBaseInfo.character_id))
        ActivatorCost.BaseCost = 0
      else
        ActivatorCost.BaseCost = curBaseCostInfo.Cost
      end
    end
    local gemCost = 0
    for slot, GemData in pairs(curCharacterGemData) do
      if 0 ~= GemData.GemID then
        local curGemCostInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemData.GemID)
        local gemLevel = GemData.Level
        local curCost = curGemCostInfo.Cost and (curGemCostInfo.Cost[gemLevel] or curGemCostInfo.Cost[#curGemCostInfo.Cost]) or 0
        local effectCost = curGemCostInfo.EffectCostAmend and (curGemCostInfo.EffectCostAmend[gemLevel] or curGemCostInfo.EffectCostAmend[#curGemCostInfo.EffectCostAmend]) or 0
        gemCost = gemCost + curCost + effectCost
      end
    end
    ActivatorCost.GemCost = gemCost
  end
  return ActivatorCost
end

function lt_CSM_PUI_WP_TeamInfo:OnClicked_GemDetail(DelegateID, GemID, GemLv)
  local gemInfo = {
    [1] = GemID,
    [2] = GemLv
  }
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Gem", gemInfo, false)
end

function lt_CSM_PUI_WP_TeamInfo:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function lt_CSM_PUI_WP_TeamInfo:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local headImageM = ImgWidget:GetDynamicMaterial()
  headImageM:SetTextureParameterValue(MaterialName, Texture)
end

function lt_CSM_PUI_WP_TeamInfo:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

return lt_CSM_PUI_WP_TeamInfo
