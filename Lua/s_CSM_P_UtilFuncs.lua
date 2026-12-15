local s_CSM_P_UtilFuncs = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_UtilFuncs:OnConstruct(waitingList)
end

function s_CSM_P_UtilFuncs:OnInitialize(waitingList)
end

function s_CSM_P_UtilFuncs:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_UtilFuncs:OnActive()
end

function s_CSM_P_UtilFuncs:OnClear(waitingList)
end

function s_CSM_P_UtilFuncs:OnUnInitialize()
end

function s_CSM_P_UtilFuncs:GetHeadTableRowByID(PlayerHeadID)
  if nil ~= PlayerHeadID then
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadIconTable, PlayerHeadID)
  end
  return nil
end

function s_CSM_P_UtilFuncs:GetHeadFrameTableRowByID(PlayerHeadFrameID)
  if nil ~= PlayerHeadFrameID then
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadFrameTable, PlayerHeadFrameID)
  end
  return nil
end

function s_CSM_P_UtilFuncs:GetTitleTableRowByID(PlayerTitleID)
  if nil ~= PlayerTitleID then
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TitleTable, PlayerTitleID)
  end
  return nil
end

function s_CSM_P_UtilFuncs:GetDecorationTableRowByID(PlayerDecorationID)
  if nil ~= PlayerDecorationID then
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ProfileDecorationTable, PlayerDecorationID)
  end
  return nil
end

function s_CSM_P_UtilFuncs:SetHeadIcon(IconLoader, Owner, RowData, WidgetBP)
  self:LoadAssetIcon(IconLoader, Owner, RowData.AssetPath, WidgetBP, "Img_PlayerHead")
end

function s_CSM_P_UtilFuncs:SetHeadFrame(IconLoader, Owner, RowData, WidgetBP)
  self:LoadAssetIcon(IconLoader, Owner, RowData.AssetPath, WidgetBP, "Img_Frame")
end

function s_CSM_P_UtilFuncs:SetTitle(IconLoader, Owner, RowData, WidgetBP)
  if RowData.Text ~= nil and nil ~= WidgetBP.Text_Title then
    WidgetBP.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(RowData.Text))
  end
  self:LoadAssetIcon(IconLoader, Owner, RowData.AssetPath, WidgetBP, "Img_Bg")
end

function s_CSM_P_UtilFuncs:SetTitleBg(IconLoader, Owner, RowData, WidgetBP)
  if type(RowData.AssetPath) == "string" and RowData.AssetPath ~= "" then
    IconLoader:LoadIcon(RowData.AssetPath, Owner, s_CSM_P_UtilFuncs.OnTitleBgIconLoaded, WidgetBP)
  end
end

function s_CSM_P_UtilFuncs:SetDecoration(IconLoader, Owner, RowData, WidgetBP)
  self:LoadAssetIcon(IconLoader, Owner, RowData.StrapPath, WidgetBP, "Img_Personalization")
  self:LoadAssetIcon(IconLoader, Owner, RowData.DecalPath, WidgetBP, "Img_Mask")
end

function s_CSM_P_UtilFuncs:InitDecorationHUDImg(IconLoader, Owner, RowData, WidgetBP)
  self:LoadAssetIcon(IconLoader, Owner, RowData.ArtworkPath, WidgetBP, "Img_Bg")
end

function s_CSM_P_UtilFuncs:SetCurReviewContent(Controller, Row, bJumpLocked, CloseSourceFuncName)
  if nil == Row then
    return
  end
  local GetMethodLuaObject = Controller.GetMethodLuaObject
  local IsExistMethod = false
  if GetMethodLuaObject then
    GetMethodLuaObject:SetGetMethodByItemID(Row.ID, bJumpLocked)
    GetMethodLuaObject:SetCloseSourceParam(Controller, CloseSourceFuncName)
    IsExistMethod = GetMethodLuaObject:IsExistMethod()
  else
    _SP.Logger.LogWarn("[s_CSM_P_UtilFuncs:SetCurReviewContent] GetMethodLuaObject is nil, ID=%s", tostring(Row and Row.ID))
  end
  local ItemInfo = Controller.WidgetBP and Controller.WidgetBP.ItemInfo
  if nil ~= ItemInfo and nil ~= ItemInfo.Img_Line then
    ItemInfo.Img_Line:SetVisibility(IsExistMethod and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, Row.ID)
  if nil ~= ItemInfo and nil ~= ItemInfo.Text_Description and nil ~= ItemUIInfo and nil ~= ItemUIInfo.Desc then
    ItemInfo.Text_Description:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ItemUIInfo.Desc))
  end
end

function s_CSM_P_UtilFuncs:LoadAssetIcon(IconLoader, Owner, AssetPath, WidgetBP, IconName)
  if type(AssetPath) == "string" and "" ~= AssetPath then
    IconLoader:LoadIcon(AssetPath, Owner, s_CSM_P_UtilFuncs.OnIconLoaded, WidgetBP, IconName)
  end
end

function s_CSM_P_UtilFuncs:OnIconLoaded(Texture, Widget, IconName)
  if nil == Texture or nil == Widget then
    return
  end
  local Icon = IconName and Widget[IconName]
  if nil ~= Icon then
    Icon:SetBrushFromTexture(Texture)
  end
end

function s_CSM_P_UtilFuncs:OnTitleBgIconLoaded(Texture, Widget)
  if nil == Texture or nil == Widget then
    return
  end
  if nil ~= Widget.Img_Bg then
    Widget.Img_Bg:SetBrushFromTexture(Texture)
  end
  local ImgHover = Widget.Img_Hover
  if ImgHover and ImgHover.GetDynamicMaterial then
    local HoverMaterial = ImgHover:GetDynamicMaterial()
    if HoverMaterial then
      HoverMaterial:SetTextureParameterValue("BaseColorTexture", Texture)
    end
  end
end

function s_CSM_P_UtilFuncs:RegisterTabRedDotWidget(RedDotType, RedDotWidget)
  if self.ParentSubModule.RedDotUI == nil or nil == RedDotWidget then
    return
  end
  local RegisterId = self.ParentSubModule.RedDotUI:RegisterRedDotWidget(RedDotType, RedDotWidget)
  return RegisterId
end

function s_CSM_P_UtilFuncs:RegisterItemRedDotWidget(RedDotType, RedDotWidget, ItemId)
  if self.ParentSubModule.RedDotUI == nil or nil == RedDotWidget or nil == ItemId then
    return
  end
  local RegisterId = self.ParentSubModule.RedDotUI:RegisterRedDotWidget(RedDotType, RedDotWidget, ItemId)
  return RegisterId
end

function s_CSM_P_UtilFuncs:UnRegisterRedDotWidget(RegisterID)
  if self.ParentSubModule == nil or nil == self.ParentSubModule.RedDotUI or nil == RegisterID then
    return
  end
  self.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(RegisterID)
end

return s_CSM_P_UtilFuncs
