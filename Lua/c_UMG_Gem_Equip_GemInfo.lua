local c_UMG_Gem_Equip_GemInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gem_Equip_GemInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    GemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CostTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CostTipVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NotHasGemTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InfoBtnState = _SP.CommonDefine.WidgetLuaBindingType.int32,
    EquipBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoBtnOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    UnEquipBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OperateName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemLimitTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemDescTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemSourceTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemDescVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GemLimitVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoShowIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InfoNoShowTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InfoAttributeVisi1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoAttributeVisi2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoAttributeTxt1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InfoAttributeTxt2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InfoCharEquipVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InfoCharEquipTxt = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_SourceTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GemUISystem = self.ParentSubModule.SubSystems.GemUISystem
  self.LimitInfo = {}
  self.UFV_CharacterLimitListHandle = {}
  self.UFV_CharacterLimitListReleasedHandle = {}
  self.SelectListGemHandle = self.GemUISystem.OnEventSelectListGem:Register(self, self.RefreshGemInfo)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList : PlayerDetailDataModule is nil")
    return
  end
  self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("c_UMG_Gem_Equip_CharacterList : CharacterDataSystem is nil")
    return
  end
  self:SetWidgetLuaBindingValue("VerticalBox_SourceTips_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gem_Equip_GemInfo:OnUnInitialize()
  self.GemUISystem.OnEventSelectListGem:UnRegister(self.SelectListGemHandle)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.UniFallViewHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewHandle)
    self.UniFallViewHandle = nil
  end
  if self.UniFallViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewReleasedHandle)
    self.UniFallViewReleasedHandle = nil
  end
  for _, v in pairs(self.UFV_CharacterLimitListHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.UFV_CharacterLimitListHandle = {}
  for _, v in pairs(self.UFV_CharacterLimitListReleasedHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.UFV_CharacterLimitListReleasedHandle = {}
end

function c_UMG_Gem_Equip_GemInfo:OnShow()
  self:SetWidgetLuaBindingValue("InfoShowIndex", 0)
  self:InitStaticTrans()
  self.GemId = 0
end

function c_UMG_Gem_Equip_GemInfo:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("GemLimitTitle", 1700000014)
  self:SetWidgetLuaBindingLocalizedText("GemDescTitle", 1700000015)
  self:SetWidgetLuaBindingLocalizedText("GemSourceTitle", 1700000016)
  self:SetWidgetLuaBindingLocalizedText("NotHasGemTips", 1700000017)
  self:SetWidgetLuaBindingLocalizedText("InfoNoShowTips", 1700000034)
  self:SetWidgetLuaBindingLocalizedText("InfoCharEquipTxt", 1700000037)
end

function c_UMG_Gem_Equip_GemInfo:OnHidden()
end

function c_UMG_Gem_Equip_GemInfo:OnEntryLimitInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.Logger.Log("c_UMG_Gem_Equip_GemInfo : OnEntryLimitInitialized init " .. Index)
  local CurLimitInfo = self.LimitInfo[Index]
  if Widget and CurLimitInfo then
    Widget.SPRichTextBlock_CharacterLimitCount:SetText(CurLimitInfo.Count)
    _SP.Logger.Log("c_UMG_Gem_Equip_GemInfo : OnEntryLimitInitialized finish " .. Index)
    local CharLimitListItemHeadCount = 0
    if CurLimitInfo.CharIdTab then
      CharLimitListItemHeadCount = #CurLimitInfo.CharIdTab
    end
    if self.UFV_CharacterLimitListHandle[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.UFV_CharacterLimitListHandle[Index])
    end
    if self.UFV_CharacterLimitListReleasedHandle[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.UFV_CharacterLimitListReleasedHandle[Index])
    end
    self.UFV_CharacterLimitListHandle[Index] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.UniFallView_HeadList.BP_OnEntryInitialized, self, self.RefreshCharLimitList, Index)
    self.UFV_CharacterLimitListReleasedHandle[Index] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.UniFallView_HeadList.BP_OnEntryReleased, self, self.ReleasedCharLimitList, Index)
    Widget.UniFallView_HeadList:BP_SetListItems(CharLimitListItemHeadCount)
    _SP.Logger.Log("c_UMG_Gem_Equip_GemInfo : RefreshGemInfo Gem num " .. CharLimitListItemHeadCount)
    local elementIconPath = self.GemUISystem:OnGetIconColorByElementType(CurLimitInfo.ElementType)
    self.IconLoader:LoadIcon(elementIconPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_CharacterLimitList, Index, "Image_Attribute")
  end
end

function c_UMG_Gem_Equip_GemInfo:OnEntryReleased(DelegateID, Index, Widget)
  local curIndex = Index + 1
  if self.UFV_CharacterLimitListHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UFV_CharacterLimitListHandle[Index])
    self.UFV_CharacterLimitListHandle[Index] = nil
  end
  if self.UFV_CharacterLimitListReleasedHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UFV_CharacterLimitListReleasedHandle[Index])
    self.UFV_CharacterLimitListReleasedHandle[Index] = nil
  end
end

function c_UMG_Gem_Equip_GemInfo:RefreshCharLimitList(delegateID, itemIndex, ItemListChild, LimitInfoIndex)
  local IndexNum = itemIndex + 1
  if not self.LimitInfo[LimitInfoIndex] or not self.LimitInfo[LimitInfoIndex].CharIdTab then
    return
  end
  local CharacterID = self.LimitInfo[LimitInfoIndex].CharIdTab[IndexNum]
  if not CharacterID then
    return
  end
  local headIconPath = self.GemUISystem:GetCharacterHeadIcon(CharacterID)
  if headIconPath then
    self.IconLoader:LoadIcon(headIconPath, self, self.OnLimitListLoadMaterialIcon, self.WidgetBP.UniFallView_CharacterLimitList, LimitInfoIndex, IndexNum, "Image_HeadIcon", "BaseTexture")
  else
    _SP.Logger.LogWarn("c_UMG_Gem_Equip_GemInfo : RefreshCharLimitList  GetCharacterHeadIcon  is nil")
  end
end

function c_UMG_Gem_Equip_GemInfo:ReleasedCharLimitList(delegateID, itemIndex, ItemListChild, LimitInfoIndex)
  local IndexNum = itemIndex + 1
end

function c_UMG_Gem_Equip_GemInfo:RefreshGemInfo()
  local curGemInfo = self.GemUISystem:GetGemInfoByPreviewGemListIndex()
  if not curGemInfo then
    self:SetWidgetLuaBindingValue("InfoShowIndex", 0)
    return
  end
  self:SetWidgetLuaBindingValue("InfoShowIndex", 1)
  self:SetWidgetLuaBindingLocalizedText("GemName", curGemInfo.GemData.GemName)
  local gem_desc_params = curGemInfo.GemData.GemDescParams
  if gem_desc_params and #gem_desc_params > 0 then
    self:SetWidgetLuaBindingLocalizedText("GemDesc", curGemInfo.GemData.GemDesc, nil, table.unpack(gem_desc_params))
  else
    self:SetWidgetLuaBindingLocalizedText("GemDesc", curGemInfo.GemData.GemDesc)
  end
  if curGemInfo.GemData.GemDesc and curGemInfo.GemData.GemDesc ~= "" then
    self:SetWidgetLuaBindingValue("GemDescVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("GemDescVisi", UE.ESlateVisibility.Collapsed)
  end
  if 0 ~= self.GemId and self.GemId ~= curGemInfo.GemData.ID then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Change_In)
  end
  self.GemId = curGemInfo.GemData.ID
  local GemIconM = self.WidgetBP.Image_JeweledIcon:GetDynamicMaterial()
  local gemIconPath = self.GemUISystem:OnGetIconByGemID(curGemInfo.GemData.ID)
  self.IconLoader:LoadIcon(gemIconPath, self, self.OnLoadMaterialIcon, self.WidgetBP.Image_JeweledIcon, "BaseTexture")
  self:SetMatColor(gemIconPath)
  local TypeIconM = self.WidgetBP.Image_Attribute
  local typeIconPath = self.GemUISystem:OnGetIconByGemType(curGemInfo.GemData.GemType)
  self.IconLoader:LoadIcon(typeIconPath, self, self.OnLoadIcon, self.WidgetBP.Image_Attribute)
  local curTypeData = self.GemUISystem:OnGetGemTypeData(curGemInfo.GemData.GemType)
  local typeColor = _SP.UIUtil.HexToFLinearColor(table.concat({
    "#",
    curTypeData.GemTypeColor or "FFFFFF",
    "FF"
  }))
  TypeIconM:SetColorAndOpacity(typeColor)
  if curGemInfo.GemData.GemEffectTag and curGemInfo.GemData.GemEffectTag[1] then
    self:SetWidgetLuaBindingValue("InfoAttributeVisi1", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("InfoAttributeTxt1", curGemInfo.GemData.GemEffectTag[1])
    if curGemInfo.GemData.GemEffectTag[2] then
      self:SetWidgetLuaBindingValue("InfoAttributeVisi2", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText("InfoAttributeTxt2", curGemInfo.GemData.GemEffectTag[2])
    else
      self:SetWidgetLuaBindingValue("InfoAttributeVisi2", UE.ESlateVisibility.Collapsed)
    end
  else
    self:SetWidgetLuaBindingValue("InfoAttributeVisi1", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("InfoAttributeVisi2", UE.ESlateVisibility.Collapsed)
  end
  if curGemInfo.characterID > 0 then
    local headIconPath = self.GemUISystem:GetCharacterHeadIcon(curGemInfo.characterID)
    if headIconPath then
      self:SetWidgetLuaBindingValue("InfoCharEquipVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadMaterialIcon, self.WidgetBP.Image_HeadIcon, "BaseTexture")
    else
      self:SetWidgetLuaBindingValue("InfoCharEquipVisi", UE.ESlateVisibility.Collapsed)
    end
  else
    self:SetWidgetLuaBindingValue("InfoCharEquipVisi", UE.ESlateVisibility.Collapsed)
  end
  if not curGemInfo.hasGem then
    GemIconM:SetScalarParameterValue("Desaturation", 1)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("GemLockVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    GemIconM:SetScalarParameterValue("Desaturation", 0)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("GemLockVisi", UE.ESlateVisibility.Collapsed)
  end
  self:SetCostTips()
  self.LimitInfo = self.GemUISystem:GetGemLimitInfo(curGemInfo.GemData)
  if #self.LimitInfo > 0 then
    if self.UniFallViewHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewHandle)
    end
    if self.UniFallViewReleasedHandle then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewReleasedHandle)
    end
    self.UniFallViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CharacterLimitList.BP_OnEntryInitialized, self, self.OnEntryLimitInitialized)
    self.UniFallViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CharacterLimitList.BP_OnEntryReleased, self, self.OnEntryReleased)
    _SP.Logger.Log("c_UMG_Gem_Equip_GemInfo : RefreshGemInfo Gem num " .. #self.LimitInfo)
    self.UFV_CharacterLimitListHandle = {}
    self.UFV_CharacterLimitListReleasedHandle = {}
    self.WidgetBP.UniFallView_CharacterLimitList:BP_SetListItems(#self.LimitInfo)
    self:SetWidgetLuaBindingValue("GemLimitVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("GemLimitVisi", UE.ESlateVisibility.Collapsed)
  end
  local BtnActive, OperateState, OperateName = self.GemUISystem:CheckGemOperateState()
  self:SetWidgetLuaBindingValue("EquipBtnVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UnEquipBtnVisi", UE.ESlateVisibility.Collapsed)
  if BtnActive then
    self:SetWidgetLuaBindingValue("InfoBtnOpac", 1)
    if 0 == OperateState then
      self:SetWidgetLuaBindingValue("EquipBtnVisi", UE.ESlateVisibility.Visible)
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
    elseif 1 == OperateState then
      self:SetWidgetLuaBindingValue("UnEquipBtnVisi", UE.ESlateVisibility.Visible)
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
    end
  else
    self:SetWidgetLuaBindingValue("InfoBtnOpac", 0.4)
  end
  self:SetWidgetLuaBindingLocalizedText("OperateName", OperateName or "")
  self:SetWidgetLuaBindingValue("InfoBtnState", OperateState)
end

function c_UMG_Gem_Equip_GemInfo:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Gem_Equip_GemInfo:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Gem_Equip_GemInfo:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture, false)
end

function c_UMG_Gem_Equip_GemInfo:OnLimitListLoadMaterialIcon(Texture, ListWidget, Index, InnerIndex, WidgetName, MaterialName)
  local OuterWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not OuterWidget then
    return
  end
  local InnerWidget = OuterWidget.UniFallView_HeadList:GetEntryWidgetFromItem(InnerIndex - 1)
  if not InnerWidget then
    return
  end
  local ImgWidgetM = InnerWidget[WidgetName]:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Gem_Equip_GemInfo:SetCostTips()
  local curCost = self.GemUISystem:GetPreviewTeamGemCost()
  local newCost, isOverMaxCost = self.GemUISystem:GetTeamCostAfterSlotGemChanged()
  if -1 == newCost then
    self:SetWidgetLuaBindingValue("CostTipVisi", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("CostTipVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  local CostTipsStr = ""
  local newCostColor = isOverMaxCost and "<S_Red26_O>" or "<S_White26_O>"
  local CostEndStr = isOverMaxCost and "</> <img id=\"icon_warning\"/>" or "</>"
  CostTipsStr = table.concat({
    "<S_White22_O_0.5>COST</> <S_White26_O>",
    curCost,
    "</> <img id=\"icon_levelup\"/> ",
    newCostColor,
    newCost,
    CostEndStr
  })
  self:SetWidgetLuaBindingValue("CostTips", CostTipsStr)
end

function c_UMG_Gem_Equip_GemInfo:Button_ChangeGem_OnEquipButtonClicked()
  self.GemUISystem:ChangeGemInSlot()
  self.ParentSubModule:OnGuideAction("GemGuide_Step5")
end

function c_UMG_Gem_Equip_GemInfo:Button_ChangeGem_OnUnInstallButtonClicked()
  self.GemUISystem:UnInstallGemInSlot()
end

function c_UMG_Gem_Equip_GemInfo:SetMatColor(gemIconPath)
  local ColorTab = {
    "DCC887FF",
    "8197C2FF",
    "7CAB72FF",
    "EF9284FF",
    "B389E3FF",
    "9093B4FF",
    "E88DC3FF",
    "B499CDFF",
    "CFC6DAFF"
  }
  local CurColor
  for i = 1, 9 do
    local TempStrFind = "icon_gem_00" .. tostring(i)
    local FindIndex, _, _ = string.find(gemIconPath, TempStrFind)
    if FindIndex then
      CurColor = ColorTab[i]
      break
    end
  end
  if CurColor then
    local LinearColor = _SP.UIUtil.HexToFLinearColor(CurColor)
    local Mat1 = self.WidgetBP.Image_Jeweled_Decorate_Glow_01:GetDynamicMaterial()
    local Mat2 = self.WidgetBP.Image_Jeweled_Decorate_Glow_02:GetDynamicMaterial()
    local Mat3 = self.WidgetBP.Image_Jeweled_Decorate_Particle_01:GetDynamicMaterial()
    local Mat4 = self.WidgetBP.Image_Jeweled_Decorate_Particle_02:GetDynamicMaterial()
    if Mat1 then
      Mat1:SetVectorParameterValue("BaseColor", LinearColor)
    end
    if Mat2 then
      Mat2:SetVectorParameterValue("BaseColor", LinearColor)
    end
    if Mat3 then
      Mat3:SetVectorParameterValue("BaseColor", LinearColor)
    end
    if Mat4 then
      Mat4:SetVectorParameterValue("BaseColor", LinearColor)
    end
  end
end

return c_UMG_Gem_Equip_GemInfo
