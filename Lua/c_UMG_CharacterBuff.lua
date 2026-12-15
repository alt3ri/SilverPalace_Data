local c_UMG_CharacterBuff = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterBuff:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_Ellipsis_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CharacterBuffSystem = self.ParentSubModule.SubSystems.CharacterBuff
  self.CharacterBuffSystem.OnEventBuffChanged:Bind(self, self.OnShowBuff)
  self.BuffList = {}
  self.NeedRefreshList = true
  self.NeedRefreshIcon = true
  self.bListInitFinish = true
  self.BuffListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_BuffList.BP_OnEntryInitialized, self, self.OnEntryBuffInitialized)
  self.BuffListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_BuffList.BP_OnEntryReleased, self, self.OnEntryBuffReleased)
  self.BuffListFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_BuffList.BP_OnListInitFinished, self, self.OnBuffListInitFinish)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_CharacterBuff:OnUnInitialize()
  self.CharacterBuffSystem.OnEventBuffChanged:UnBind()
  if self.BuffListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BuffListHandle)
    self.BuffListHandle = nil
  end
  if self.BuffListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BuffListReleasedHandle)
    self.BuffListReleasedHandle = nil
  end
  if self.BuffListFinishHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BuffListFinishHandle)
    self.BuffListFinishHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterBuff:OnShow()
end

function c_UMG_CharacterBuff:OnHidden()
end

function c_UMG_CharacterBuff:RebuildBuffList(InBuffList)
  local newBuffList = {}
  for i = 1, #InBuffList do
    if InBuffList[i].BuffEffectID and 0 ~= InBuffList[i].BuffEffectID then
      newBuffList[#newBuffList + 1] = InBuffList[i]
    end
  end
  return newBuffList
end

function c_UMG_CharacterBuff:OnShowBuff(InBuffList)
  if not self.bListInitFinish then
    return
  end
  InBuffList = self:RebuildBuffList(InBuffList)
  if #InBuffList ~= #self.BuffList then
    self.NeedRefreshList = true
    self.NeedRefreshIcon = true
  else
    self.NeedRefreshList = false
    self.NeedRefreshIcon = false
    for i = 1, #InBuffList do
      if self.BuffList[i].BuffEffectID ~= InBuffList[i].BuffEffectID then
        self.NeedRefreshIcon = true
        break
      end
    end
  end
  self.BuffList = {}
  _SP.CopyTable(InBuffList, self.BuffList)
  if self.NeedRefreshList then
    local listLen = #self.BuffList
    self:SetWidgetLuaBindingValue("Image_Ellipsis_Visibility", listLen > 9 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    listLen = math.min(listLen, 9)
    self.WidgetBP.UniFallView_BuffList:BP_SetListItems(listLen)
    self.bListInitFinish = 0 == listLen and true or false
  else
    self:RefreshBuffList()
  end
end

function c_UMG_CharacterBuff:RefreshBuffList()
  for k, v in ipairs(self.BuffList) do
    local Widget = self.WidgetBP.UniFallView_BuffList:GetEntryWidgetFromItem(k - 1)
    if Widget then
      self:ShowWidgetInfo(Widget, v, k)
    end
  end
end

function c_UMG_CharacterBuff:OnEntryBuffInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    self:ShowWidgetInfo(Widget, self.BuffList[Index], Index)
  end
end

function c_UMG_CharacterBuff:OnEntryBuffReleased(DelegateID, Index, Widget)
end

function c_UMG_CharacterBuff:OnBuffListInitFinish(DelegateID)
  self.bListInitFinish = true
end

function c_UMG_CharacterBuff:ShowWidgetInfo(EntryWidget, BuffItem, index)
  local BuffInfo = self.CharacterBuffSystem:GetBuffInfo(BuffItem.BuffEffectID)
  if BuffInfo and BuffInfo.IconPath then
    local BuffExpireTime = 0
    if BuffItem.OutsideBuffData == nil then
      BuffExpireTime = BuffItem.LifeExpireTime
    elseif -1 ~= BuffItem.LifeTime then
      BuffExpireTime = self.CharacterBuffSystem.BuffLeftTime[BuffItem.BuffEffectID] or 0
    else
      BuffExpireTime = BuffItem.LifeTime
    end
    local BuffLifeTime = BuffItem.LifeTime
    local Percent = BuffExpireTime / BuffLifeTime
    local min, max = 0.17, 0.83
    Percent = self:ProgressBar_Repercent(Percent) * (max - min) + min
    local IconShapeType = BuffInfo.IconShapeType or _SP.DataManager.DataEnumTypeConfig.BuffIconShapeType.Round
    self.IconLoader:LoadIcon(BuffInfo.IconPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_BuffList, index, "Image_Icon")
    EntryWidget.WidgetSwitcher_icon:SetVisibility(UE.ESlateVisibility.Collapsed)
    EntryWidget.Switcher_Type:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if IconShapeType == _SP.DataManager.DataEnumTypeConfig.BuffIconShapeType.Round then
      EntryWidget.Switcher_Type:SetActiveWidgetIndex(0)
      EntryWidget.time_circle:SetVisibility(UE.ESlateVisibility.Collapsed)
      EntryWidget.Progress_circle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      EntryWidget.Progress_circle:SetPercent(Percent)
      EntryWidget.Progress_circle:SetFillColorAndOpacity(EntryWidget.BuffColor[BuffInfo.BuffColor or 1])
    else
      EntryWidget.Switcher_Type:SetActiveWidgetIndex(1)
      EntryWidget.time_triangle:SetVisibility(UE.ESlateVisibility.Collapsed)
      EntryWidget.Progress_triangle:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      EntryWidget.Progress_triangle:SetPercent(Percent)
      EntryWidget.Progress_triangle:SetFillColorAndOpacity(EntryWidget.BuffColor[BuffInfo.BuffColor or 1])
    end
    EntryWidget.Image_Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if BuffItem.BuffGrade > 0 then
      EntryWidget.Text_level:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      EntryWidget.Text_level:SetText(tostring(BuffItem.BuffGrade))
    else
      EntryWidget.Text_level:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if BuffInfo.Propensity then
      EntryWidget.Switcher_Buff:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      EntryWidget.Switcher_Buff:SetActiveWidgetIndex(BuffInfo.Propensity and 1 or 0)
    else
      EntryWidget.Switcher_Buff:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    EntryWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    EntryWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterBuff:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_CharacterBuff:HexToFLinearColor(hex)
  local hex = hex:gsub("#", "")
  local r = tonumber("0x" .. hex:sub(1, 2)) / 255
  local g = tonumber("0x" .. hex:sub(3, 4)) / 255
  local b = tonumber("0x" .. hex:sub(5, 6)) / 255
  local a = 1
  if 8 == string.len(hex) then
    a = tonumber("0x" .. hex:sub(7, 8)) / 255
  end
  local LinearColor = _SP.BaseType.FLinearColor:new(r, g, b, a)
  return _SP.TypeConversion.toUELinearColor(LinearColor)
end

function c_UMG_CharacterBuff:Linear2Area(x)
  if x <= 0 then
    return 0
  end
  if x >= 1 then
    return 1
  end
  local term1 = (x - 0.5) * math.sqrt(x - x * x)
  local term2 = math.asin(2 * x - 1) / 4
  local term3 = math.pi / 8
  local total = term1 + term2 + term3
  return total / 0.8
end

function c_UMG_CharacterBuff:ProgressBar_Repercent(area)
  local tolerance = 1.0E-5
  local left, right = 0.0, 1
  local max_iterations = 10
  local mid = 0.5
  for _ = 1, max_iterations do
    mid = (left + right) / 2
    local current_area = self:Linear2Area(mid)
    if tolerance > math.abs(current_area - area) then
      return mid
    elseif area > current_area then
      left = mid
    else
      right = mid
    end
  end
  return mid
end

return c_UMG_CharacterBuff
