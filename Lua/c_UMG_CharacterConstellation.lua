local c_UMG_CharacterConstellation = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterConstellation:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharC_Slot_6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_6_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_6_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_6_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_6_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_6_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_6_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_6_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_5_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_5_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_5_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_5_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_4_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_4_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_4_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_4_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_3_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_3_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_3_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_3_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_View_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_2_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_2_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_2_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_2_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharC_Slot_1_Img_Light_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_Text_Name_NotActivated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_1_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_Text_Name_Activated_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharC_Slot_1_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharC_Slot_1_Activatable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.DataSystem = self.ParentSubModule.SubSystems.ConstellationData
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RedDotRegisterIdMap = {}
  self.DelayDuration = 0
end

function c_UMG_CharacterConstellation:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:UnRegisterContent(self, true)
  end
  if nil ~= training_module and nil ~= training_module.RedDotUI then
    for _, register_id in pairs(self.RedDotRegisterIdMap) do
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(register_id)
    end
    _SP.SPUtil.ResetTable(self.RedDotRegisterIdMap)
  end
end

function c_UMG_CharacterConstellation:OnShow()
  local trainingModule = self:GetTrainingModule()
  if not trainingModule then
    _SP.Logger.LogError("c_UMG_CharacterConstellation:OnShow trainingModule is nil")
    return
  end
  trainingModule:RegisterContent(self)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_CharacterConstellation:OnShow PlayerDetailDataModule is nil")
    return
  end
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  if SPSequenceManager then
    self.ConstellationSequenceEventHandle = SPSequenceManager:RegisterSequenceEventDelegate_Deprecated(self, self.OnDelayShow)
  end
  self.ConstellationActiveHandle = self.PlayerDetailDataModule:RegisterCharacterConstellationActive(self, self.UpdateUI)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.DelayShowTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.DelayShowTimer:Bind(self, self.OnDelayShow)
  if self.DelayDuration > 0 then
    self.DelayShowTimer:Start(false, self.DelayDuration)
    _SP.Logger.LogFormat("c_UMG_CharacterConstellation:OnShow Start Animation Timer. Duration : %f", self.DelayDuration)
  end
  for i = 1, 6 do
    self.WidgetBinding[string.format("CharC_Slot_%d_RenderOpacity", i)] = 0
    self[string.format("BindEvent_CharC_Slot_%d_Btn_Click_OnClicked", i)] = function()
      self:OnSlotClicked(i)
    end
    self[string.format("BindEvent_CharC_Slot_%d_Btn_Click_OnHovered", i)] = function()
      self:OnSlotHovered(i)
    end
    self[string.format("BindEvent_CharC_Slot_%d_Btn_Click_OnUnhovered", i)] = function()
      self:OnSlotUnhovered(i)
    end
  end
  self:InitText()
  self:UpdateUI()
end

function c_UMG_CharacterConstellation:OnHidden()
  if self.ConstellationActiveHandle then
    self.PlayerDetailDataModule:UnRegisterCharacterConstellationActive(self.ConstellationActiveHandle)
    self.ConstellationActiveHandle = nil
  end
  if self.ConstellationSequenceEventHandle then
    local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
    if SPSequenceManager then
      SPSequenceManager:UnRegisterSequenceEventDelegate_Deprecated(self.ConstellationSequenceEventHandle)
    end
    self.ConstellationSequenceEventHandle = nil
  end
  if self.DelayShowTimer then
    self.DelayShowTimer:UnBind()
    self.DelayShowTimer = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.DelayDuration = 0
end

function c_UMG_CharacterConstellation:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  if training_func_before == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.CognitoActive then
    self.DelayDuration = self.WidgetBP.OutDuration
  end
end

function c_UMG_CharacterConstellation:Common_Out_OnAnimationEnd()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:UnRegisterContent(self)
  end
  c_UMG_CharacterConstellation.Super.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_CharacterConstellation:OnCoreTick(deltaTime)
  if self.DelayShowTimer and self.DelayShowTimer:IsStart() then
    self.DelayShowTimer:TickEvent(deltaTime)
  end
end

function c_UMG_CharacterConstellation:OnDelayShow()
  if not self.DataSystem:IsConstellationPosInit() then
    local posList = {}
    local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
    if SPSequenceManager then
      posList = SPSequenceManager:GetConstellationSlotUILocations()
    end
    for index = 1, 6 do
      if posList and posList[index] then
        local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP[string.format("CharC_Slot_%d", index)])
        if slot then
          local LocalX, LocalY = UE.USPUIFunctionLibrary.ScreenToWidgetLocal(self.WidgetBP.CanvasPanel_Root, posList[index].X, posList[index].Y, nil, nil)
          slot:SetPosition(UE.FVector2D(LocalX, LocalY))
        end
      end
    end
    self.DataSystem:SetConstellationPosInit(true)
    _SP.Logger.LogFormat("c_UMG_CharacterConstellation:OnDelayShow Init Constellation Position")
  end
  for index = 1, 6 do
    self.WidgetBinding[string.format("CharC_Slot_%d_RenderOpacity", index)] = 1
    local widget = self.WidgetBP[string.format("CharC_Slot_%d", index)]
    if widget then
      widget:PlayAnimation(widget.Start_In)
    end
  end
  _SP.Logger.LogFormat("c_UMG_CharacterConstellation:OnDelayShow Constellation Play Start_In Animation")
end

function c_UMG_CharacterConstellation:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
  self.original = 1
end

function c_UMG_CharacterConstellation:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
  self:ReportClickAction(1)
end

function c_UMG_CharacterConstellation:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
  for i = 1, 6 do
    local widget = self.WidgetBP[string.format("CharC_Slot_%d", i)]
    if widget then
      widget:PlayAnimation(widget.Switch_In)
    end
  end
  self.original = 2
  self:UpdateUI()
end

function c_UMG_CharacterConstellation:InitText()
  self:SetWidgetLuaBindingLocalizedText("Btn_View_Text_Info_Text", 1622010002)
end

function c_UMG_CharacterConstellation:UpdateUI()
  local constellationInfoList = self.PlayerDetailDataModule:GetCharacterConstellationDisplayInfo(self:GetCurrentCharacterTableID())
  self.CurCharacterData = self.DataSystem:GetCurCharacterData()
  for i = 1, #constellationInfoList do
    self:InitSlotWidget(i, constellationInfoList[i])
  end
  local training_module = self:GetTrainingModule()
  if training_module.RedDotUI ~= nil then
    for _, register_id in pairs(self.RedDotRegisterIdMap) do
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(register_id)
    end
    _SP.SPUtil.ResetTable(self.RedDotRegisterIdMap)
    if self.CurCharacterData ~= nil then
      for i = 1, 6 do
        local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType[string.format("Character_Constellation_Activatable_%d", i)]
        local SlotWidget = self.WidgetBP[string.format("CharC_Slot_%d", i)]
        if nil ~= RedDotType and nil ~= SlotWidget then
          self.RedDotRegisterIdMap[i] = training_module.RedDotUI:RegisterRedDotWidget(RedDotType, SlotWidget.UMG_Common_RedDot, self.CurCharacterData.inst_id)
        end
      end
    end
  end
end

function c_UMG_CharacterConstellation:InitSlotWidget(index, ConstellationInfo)
  self:SetWidgetLuaBindingLocalizedText(string.format("CharC_Slot_%d_Text_Name_Activated_Text", index), ConstellationInfo.Name)
  self:SetWidgetLuaBindingLocalizedText(string.format("CharC_Slot_%d_Text_Name_NotActivated_Text", index), ConstellationInfo.Name)
  self.IconLoader:LoadIcon(string.format(self.ParentSubModule.SubModuleConfig.ShadowConstellationNumPath, index, index), self, self.OnIconLoad, index, true)
  local curConstellationLevel = self.PlayerDetailDataModule:GetCharacterConstellationLevel(self:GetCurrentCharacterInstID())
  if index <= curConstellationLevel then
    self.WidgetBinding[string.format("CharC_Slot_%d_Img_Light_Visibility", index)] = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding[string.format("CharC_Slot_%d_Img_Light_1_Visibility", index)] = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding[string.format("CharC_Slot_%d_Activatable_Visibility", index)] = UE.ESlateVisibility.Collapsed
    self.WidgetBinding[string.format("CharC_Slot_%d_Activated_Visibility", index)] = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding[string.format("CharC_Slot_%d_NotActivated_Visibility", index)] = UE.ESlateVisibility.Collapsed
    self.IconLoader:LoadIcon(string.format(self.ParentSubModule.SubModuleConfig.ActiveConstellationNumPath, index, index), self, self.OnIconLoad, index, false)
  elseif index == curConstellationLevel + 1 and self.PlayerDetailDataModule:IsActiveConstellationCostEnough(self:GetCurrentCharacterTableID()) and self.CurCharacterData and self.CurCharacterData:IsServerData() then
    self.WidgetBinding[string.format("CharC_Slot_%d_Img_Light_Visibility", index)] = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding[string.format("CharC_Slot_%d_Img_Light_1_Visibility", index)] = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding[string.format("CharC_Slot_%d_Activatable_Visibility", index)] = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding[string.format("CharC_Slot_%d_Activated_Visibility", index)] = UE.ESlateVisibility.Collapsed
    self.WidgetBinding[string.format("CharC_Slot_%d_NotActivated_Visibility", index)] = UE.ESlateVisibility.SelfHitTestInvisible
    self.IconLoader:LoadIcon(string.format(self.ParentSubModule.SubModuleConfig.ActiveConstellationNumPath, index, index), self, self.OnIconLoad, index, false)
  else
    self.WidgetBinding[string.format("CharC_Slot_%d_Img_Light_Visibility", index)] = UE.ESlateVisibility.Collapsed
    self.WidgetBinding[string.format("CharC_Slot_%d_Img_Light_1_Visibility", index)] = UE.ESlateVisibility.Collapsed
    self.WidgetBinding[string.format("CharC_Slot_%d_Activatable_Visibility", index)] = UE.ESlateVisibility.Collapsed
    self.WidgetBinding[string.format("CharC_Slot_%d_Activated_Visibility", index)] = UE.ESlateVisibility.Collapsed
    self.WidgetBinding[string.format("CharC_Slot_%d_NotActivated_Visibility", index)] = UE.ESlateVisibility.SelfHitTestInvisible
    self.IconLoader:LoadIcon(string.format(self.ParentSubModule.SubModuleConfig.NotActiveConstellationNumPath, index, index), self, self.OnIconLoad, index, false)
  end
end

function c_UMG_CharacterConstellation:OnSlotClicked(index)
  if self.DataSystem then
    self:ReportClickAction(2, index)
    self.DataSystem:ShowCharacterConstellationDetails(index)
  end
end

function c_UMG_CharacterConstellation:OnSlotHovered(index)
  if self.DataSystem then
    self.DataSystem:OnMouseEnterOrLeaveConstellationPoint(index, true)
  end
end

function c_UMG_CharacterConstellation:OnSlotUnhovered(index)
  if self.DataSystem then
    self.DataSystem:OnMouseEnterOrLeaveConstellationPoint(index, false)
  end
end

function c_UMG_CharacterConstellation:BindEvent_Btn_View_ButtonClickedEvent()
  if self.DataSystem then
    self.DataSystem:ShowCharacterConstellationDetails()
  end
end

function c_UMG_CharacterConstellation:OnIconLoad(texture, index, bShadowImage)
  local widget = self.WidgetBP[string.format("CharC_Slot_%d", index)]
  if texture and widget then
    if bShadowImage then
      widget.Icon_Num_Shadow:SetBrushFromTexture(texture)
    else
      widget.Icon_Num:SetBrushFromTexture(texture)
    end
  end
end

function c_UMG_CharacterConstellation:ReportClickAction(button_name, star_id)
  if self.PlayerDetailDataModule == nil then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = training_module:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  local event_data = training_module:BorrowReportTable()
  event_data.original = self.original or 1
  event_data.button_name = button_name
  event_data.star_id = star_id or self.PlayerDetailDataModule:GetCharacterConstellationLevel(character_data.inst_id)
  training_module:ReportCharacterTraining("Click", "Constellation", "Constellation_Main_Click", event_data)
end

return c_UMG_CharacterConstellation
