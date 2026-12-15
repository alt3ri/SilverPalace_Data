local c_UMG_AffinityUI_Action_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Action_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.TabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Action.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
  self.AffinityModule = self.ParentSubModule:GetOtherSubModule("Affinity")
  if not self.AffinityModule then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnInitialize self.AffinityModule is nil")
  end
  self.AffinityAssistantModule = self:GetOtherSubModule("AffinityAssistant")
  if not self.AffinityAssistantModule then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnInitialize self.AffinityAssistantModule is nil")
  end
  self.SequenceCheckTolerance = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AffinityConstConfig, "CheckTolerance")) or 0
  self.AffinityAnimationListUISys = self.ParentSubModule.SubSystems.AffinityAnimationListUI
  self.ListIndex2AnimType = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TabClickBind = {}
  self.TabClickBind2 = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.ActionRedDotRegIDs = {}
end

function c_UMG_AffinityUI_Action_Panel:OnUnInitialize()
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
  if self.TabSingleInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabSingleInitHandle)
    self.TabSingleInitHandle = nil
  end
  if self.TabCoupleInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabCoupleInitHandle)
    self.TabCoupleInitHandle = nil
  end
  self.AffinityModule = nil
  self.AffinityAssistantModule = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for k, v in pairs(self.TabClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind = nil
  for k, v in pairs(self.TabClickBind2) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind2 = nil
  self:UnRegisterAllActionRedDot()
end

function c_UMG_AffinityUI_Action_Panel:OnShow()
  if not self.AffinityModule then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnShow self.AffinityModule is nil")
    return
  end
  if not self.AffinityAnimationListUISys then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnShow self.AffinityAnimationListUISys is nil")
    return
  end
  self.CharacterID = self.AffinityAnimationListUISys:GetCharacterID()
  if not self.CharacterID then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnShow self.CharacterID is nil")
    return
  end
  self.CharacterUID = self.AffinityAnimationListUISys:GetCharacterUID()
  if not self.CharacterUID then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnShow self.CharacterUID is nil")
    return
  end
  self.AffinityAnimationDataList = self.AffinityModule:GetAnimationListByCharacterID(self.CharacterID)
  if not self.AffinityAnimationDataList then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnShow self.AffinityAnimationDataList is nil self.CharacterID: %s", tostring(self.CharacterID))
    return
  end
  self.AffinityAnimationDataListOfSingle = {}
  self.AffinityAnimationDataListOfCouple = {}
  self.RealAnimationListCount = 0
  self.ListIndex2AnimType = {}
  if #self.AffinityAnimationDataList > 0 then
    self.WidgetBP.UniFallView_Action:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    for i = 1, #self.AffinityAnimationDataList do
      if self.AffinityAnimationDataList[i].AnimType == _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Single then
        table.insert(self.AffinityAnimationDataListOfSingle, self.AffinityAnimationDataList[i])
      elseif self.AffinityAnimationDataList[i].AnimType == _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Couple then
        table.insert(self.AffinityAnimationDataListOfCouple, self.AffinityAnimationDataList[i])
      else
        _SP.Logger.LogWarn("c_UMG_AffinityUI_Action_Panel:OnShow self.AffinityAnimationDataList[i].AnimType Invalid self.AffinityAnimationDataList[i].AnimType: %s", tostring(self.AffinityAnimationDataList[i].AnimType))
      end
    end
    if #self.AffinityAnimationDataListOfSingle > 0 then
      self.RealAnimationListCount = self.RealAnimationListCount + 1
      self.ListIndex2AnimType[self.RealAnimationListCount] = _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Single
    end
    if #self.AffinityAnimationDataListOfCouple > 0 then
      self.RealAnimationListCount = self.RealAnimationListCount + 1
      self.ListIndex2AnimType[self.RealAnimationListCount] = _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Couple
    end
    if self.RealAnimationListCount > 0 then
      self.WidgetBP.UniFallView_Action:BP_SetListItems(self.RealAnimationListCount)
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnShow self.RealAnimationListCount <= 0 self.RealAnimationListCount: %s", tostring(self.RealAnimationListCount))
    end
  else
    self.WidgetBP.UniFallView_Action:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_Action_Panel:OnHidden()
  self:UnRegisterAllActionRedDot()
end

function c_UMG_AffinityUI_Action_Panel:_LogAffinityDateDiag(Stage, DelegateID, AnimationData)
end

function c_UMG_AffinityUI_Action_Panel:OnTabEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Action_Panel:OnTabEntryInitialized Widget is nil!")
    return
  end
  local AnimType = self.ListIndex2AnimType[Index]
  if not AnimType then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Action_Panel:OnTabEntryInitialized AnimType is invalid! Index: %s", Index)
    return
  end
  Widget.Text_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000127))
  local AffinityAnimationDataList
  if AnimType == _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Single then
    AffinityAnimationDataList = self.AffinityAnimationDataListOfSingle
    if self.TabSingleInitHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TabSingleInitHandle)
      self.TabSingleInitHandle = nil
    end
    if #AffinityAnimationDataList > 0 then
      self.TabSingleInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView.BP_OnEntryInitialized, self, self.OnTabSingleEntryInitialized, AffinityAnimationDataList, true)
      Widget.UniFallView:BP_ResetItems(#AffinityAnimationDataList)
      Widget.UniFallView:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.UniFallView:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif AnimType == _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Couple then
    AffinityAnimationDataList = self.AffinityAnimationDataListOfCouple
    if self.TabCoupleInitHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TabCoupleInitHandle)
      self.TabCoupleInitHandle = nil
    end
    if #AffinityAnimationDataList > 0 then
      self.TabCoupleInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView.BP_OnEntryInitialized, self, self.OnTabSingleEntryInitialized, AffinityAnimationDataList, false)
      Widget.UniFallView:BP_ResetItems(#AffinityAnimationDataList)
      Widget.UniFallView:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.UniFallView:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Action_Panel:OnTabEntryInitialized AnimType is invalid! Index: %s", Index)
    return
  end
end

function c_UMG_AffinityUI_Action_Panel:OnTabSingleEntryInitialized(DelegateID, Index, Widget, AffinityAnimationDataList, BSingle)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Action_Panel:OnTabSingleEntryInitialized Widget is nil!")
    return
  end
  if not AffinityAnimationDataList then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Action_Panel:OnTabSingleEntryInitialized AffinityAnimationDataList is nil!")
    return
  end
  local AffinityAnimationData = AffinityAnimationDataList[Index]
  if not AffinityAnimationData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Action_Panel:OnTabSingleEntryInitialized AffinityAnimationData is nil! Index: %s", Index)
    return
  end
  if AffinityAnimationData.bUnlock then
    Widget.Sw_State:SetActiveWidgetIndex(0)
  else
    Widget.Sw_State:SetActiveWidgetIndex(1)
    Widget.Img_Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  Widget.Img_ActionIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  if AffinityAnimationData.IconPath and AffinityAnimationData.IconPath ~= "" then
    self.IconLoader:LoadIcon(AffinityAnimationData.IconPath, self, self.SetTextureAsset, Widget.Img_ActionIcon)
  else
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Action_Panel:OnTabSingleEntryInitialized IconPath is invalid! AffinityAnimationData.IconPath: %s", tostring(AffinityAnimationData.IconPath))
  end
  Widget.Text_Prompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  if AffinityAnimationData.Name then
    Widget.Text_Prompt:SetText(_SP.MultiLanguageManager:GetLanguageTransData(AffinityAnimationData.Name))
    Widget.Text_Prompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Action_Panel:OnTabSingleEntryInitialized Name is invalid! AffinityAnimationData.Name: %s", tostring(AffinityAnimationData.Name))
  end
  if BSingle then
    if self.TabClickBind[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind[Index])
      self.TabClickBind[Index] = nil
    end
    self.TabClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabClick, AffinityAnimationData)
  else
    if self.TabClickBind2[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind2[Index])
      self.TabClickBind2[Index] = nil
    end
    self.TabClickBind2[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabClick, AffinityAnimationData)
  end
  self:RegisterActionRedDot(Widget, AffinityAnimationData.ID)
end

function c_UMG_AffinityUI_Action_Panel:RegisterActionRedDot(Widget, AnimationID)
  if not (self.RedDotUIModule and AnimationID) or not self.CharacterID then
    return
  end
  if self.ActionRedDotRegIDs[AnimationID] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ActionRedDotRegIDs[AnimationID])
    self.ActionRedDotRegIDs[AnimationID] = nil
  end
  local RedDotWidget = Widget and Widget.UMG_Common_RedDot
  if RedDotWidget then
    local LeafDynamicId = AnimationID
    local RedDotSys = self.AffinityModule and self.AffinityModule:GetSubModuleSystem("AffinityRedDot")
    if RedDotSys then
      LeafDynamicId = RedDotSys:CalcAnimationDynamicId(self.CharacterID, AnimationID)
    end
    self.ActionRedDotRegIDs[AnimationID] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_AnimationItem, RedDotWidget, LeafDynamicId)
  end
end

function c_UMG_AffinityUI_Action_Panel:UnRegisterAllActionRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.ActionRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.ActionRedDotRegIDs = {}
end

function c_UMG_AffinityUI_Action_Panel:FindAffinityAnimationInList(AnimationID)
  if not (AnimationID and self.WidgetBP) or not self.ListIndex2AnimType then
    return nil
  end
  for OuterIndex, AnimType in pairs(self.ListIndex2AnimType) do
    local AffinityAnimationDataList
    if AnimType == _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Single then
      AffinityAnimationDataList = self.AffinityAnimationDataListOfSingle
    elseif AnimType == _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Couple then
      AffinityAnimationDataList = self.AffinityAnimationDataListOfCouple
    end
    if AffinityAnimationDataList then
      for InnerIndex, AffinityAnimationData in ipairs(AffinityAnimationDataList) do
        if AffinityAnimationData.ID == AnimationID then
          local OuterWidget = self.WidgetBP.UniFallView_Action:GetEntryWidgetFromItem(OuterIndex - 1)
          if not OuterWidget or not OuterWidget.UniFallView then
            return nil
          end
          return OuterWidget.UniFallView:GetEntryWidgetFromItem(InnerIndex - 1)
        end
      end
    end
  end
  return nil
end

function c_UMG_AffinityUI_Action_Panel:OnTabClick(DelegateID, AffinityAnimationData)
  self:_LogAffinityDateDiag("OnTabClick", DelegateID, AffinityAnimationData)
  if not self.AffinityModule then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnTabClick self.AffinityModule is nil")
    return
  end
  self.AffinityModule:TrackDataReport_Affinity_TogetherClick({
    fav_character_id = self.CharacterID or 0,
    motion_id = AffinityAnimationData and AffinityAnimationData.ID or 0,
    is_unlock = AffinityAnimationData and AffinityAnimationData.bUnlock and "1" or "0"
  })
  local Popup = self:GetOtherSubModule("Popup")
  if not AffinityAnimationData.bUnlock then
    if Popup then
      Popup:ShowToastWidgetByID(1951000136, nil, AffinityAnimationData.UnlockAffinityLevel)
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnTabClick Popup module is nil")
    end
    return
  end
  local RelyOnType = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.RelyOn
  if AffinityAnimationData.InteractionType == RelyOnType then
    if Popup then
      Popup:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.RelyOnActionToastID, nil)
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnTabClick Popup module is nil")
    end
    return
  end
  local AffinityAnimationListUISys = self.AffinityAnimationListUISys
  if AffinityAnimationListUISys and AffinityAnimationListUISys:IsFromAffinityAssistant() then
    local InteractID = AffinityAnimationListUISys:GetInteractID()
    local NpcInstanceID = AffinityAnimationListUISys:GetNpcInstanceID()
    local AnimationID = AffinityAnimationData.ID
    if not (InteractID and not (InteractID <= 0) and NpcInstanceID and not (NpcInstanceID <= 0) and AnimationID) or AnimationID <= 0 then
      _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnTabClick affinity assistant context is invalid InteractID:%d NpcInstanceID:%d AnimationID:%d", InteractID or 0, NpcInstanceID or 0, AnimationID or 0)
      return
    end
    local bCanPlaySequence = false
    if self.AffinityAssistantModule then
      local CheckParams = {
        Radius = AffinityAnimationData.CheckRadius,
        Height = AffinityAnimationData.CheckHeight,
        Tolerance = self.SequenceCheckTolerance,
        OffsetDistance = AffinityAnimationData.OffsetDistance,
        OffsetYaw = AffinityAnimationData.OffsetYaw
      }
      bCanPlaySequence = self.AffinityAssistantModule:CheckCanPlaySequence(InteractID, AffinityAnimationData.ScenarioID, CheckParams)
    else
      _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnTabClick self.AffinityAssistantModule is nil")
    end
    if not bCanPlaySequence then
      self:_LogAffinityDateDiag("Blocked.Sequence", DelegateID, AffinityAnimationData)
      if Popup then
        Popup:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.SequenceBlockedToastID, nil)
      else
        _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnTabClick Popup module is nil")
      end
      return
    end
    AffinityAnimationListUISys:ExitAffinityAnimationListUI()
    self.AffinityModule:ReqEnterRomanticDateByInteractID(InteractID, NpcInstanceID, AnimationID)
    return
  end
  if not self.CharacterUID then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:OnTabClick self.CharacterUID is nil")
  else
    self.AffinityModule:ReqPlayAnimation(self.CharacterUID, AffinityAnimationData.ID)
  end
end

function c_UMG_AffinityUI_Action_Panel:OnAffinityAnimationStart(CharacterUID, AnimationID)
  if self.bIsShow then
    self:PlayAnimation("Common_In")
  end
end

function c_UMG_AffinityUI_Action_Panel:OnAffinityAnimationStop(CharacterUID, AnimationID, BNormalStop)
  if self.bIsShow then
    self:PlayAnimation("Common_Out")
  end
end

function c_UMG_AffinityUI_Action_Panel:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  WidgetBp:SetBrushFromTexture(Texture, true)
end

function c_UMG_AffinityUI_Action_Panel:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if not self.AffinityAnimationListUISys then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent self.AffinityAnimationListUISys is nil")
    return
  end
  self.AffinityAnimationListUISys:ExitAffinityAnimationListUI()
  if not self.AffinityModule then
    _SP.Logger.LogError("c_UMG_AffinityUI_Action_Panel:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent self.AffinityModule is nil")
    return
  end
  self.AffinityModule:UnlockFollowAssistantInteraction()
end

return c_UMG_AffinityUI_Action_Panel
