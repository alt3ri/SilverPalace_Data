local c_UMG_MainMenu_CoreFuncList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainMenu_CoreFuncList:OnInitialize()
  self.QuickWheelModule = self:GetOtherSubModule("QuickWheelModule")
  self:RegisterCustomView()
  local PathInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuPathTable)
  if PathInfos and PathInfos[4] then
    self.IconPath = PathInfos[4].IconPath
  else
    _SP.Logger.LogCfgError("C_MainMenuPathTable", nil, nil, "c_UMG_MainMenu:InitButtonInfos MainMenuPathTable[4].IconPath is nil")
  end
end

function c_UMG_MainMenu_CoreFuncList:OnUnInitialize()
  self:UnRegisterCustomView()
  self:UnRegisterAllRedDotWidget()
end

function c_UMG_MainMenu_CoreFuncList:RegisterCustomView()
  self:UnRegisterCustomView()
  self.CustomViewInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_CoreFunc.BP_OnEntryInitialized, self, self.OnCustomViewInitialized)
  self.CustomViewEntryReleased = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_CoreFunc.BP_OnEntryReleased, self, self.OnCustomViewEntryReleased)
end

function c_UMG_MainMenu_CoreFuncList:UnRegisterCustomView()
  if self.BtnOnClicked then
    for k, v in pairs(self.BtnOnClicked) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
  end
  self.BtnOnClicked = {}
  if self.CustomViewInitialized then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomViewInitialized)
    self.CustomViewInitialized = nil
  end
  if self.CustomViewEntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomViewEntryReleased)
    self.CustomViewEntryReleased = nil
  end
end

function c_UMG_MainMenu_CoreFuncList:OnShow()
end

function c_UMG_MainMenu_CoreFuncList:OnHidden()
end

function c_UMG_MainMenu_CoreFuncList:SetCoreFuncListData(DataList, OwnerController, Position)
  self.MenuBtnInfos = DataList
  self.OwnerController = OwnerController
  self.Position = Position
  self.WidgetBP.CustomView_CoreFunc:SetEntryList(self:GetPartialInfo(self.MenuBtnInfos))
end

function c_UMG_MainMenu_CoreFuncList:OnCustomViewInitialized(_, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  if not self.BtnList then
    self.BtnList = {}
  end
  self.BtnList[Index] = Widget
  local BtnInfo = self.MenuBtnInfos[Index]
  if BtnInfo and not BtnInfo.Nil then
    local IconPath = self.IconPath .. BtnInfo.IconName .. "." .. BtnInfo.IconName
    local BtnName = self:GetTextUseID(BtnInfo.TransID)
    Widget.Text_Name:SetText(BtnName)
    self:RegisterRedDotWidgetToRedDotModule(BtnInfo.RedDotID, Widget)
    if Widget.Img_Icon then
      self:LoadIcon(IconPath, self, self.OnLoadImageIcon, Widget.Img_Icon)
    end
    if Widget.WBPSetDisableNotHit then
      Widget:WBPSetDisableNotHit(false)
    end
    local bStoreDisableByServerDisabled = false
    if Widget.Panel_Abnormal then
      local StoreUIJumpID = self.ParentSubModule.SubModuleConfig.StoreUIJumpID
      if StoreUIJumpID and BtnInfo.JumpID == StoreUIJumpID then
        local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.StoreUI
        local ServerDisableSource = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.ServerDisable
        bStoreDisableByServerDisabled = _SP.SystemFunctionController:IsSystemFunctionDisableByReason(SystemFunctionType, ServerDisableSource)
      end
      Widget.Panel_Abnormal:SetVisibility(bStoreDisableByServerDisabled and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
    self.BtnOnClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickedBtn, Index)
    if Widget.Btn_Click then
      Widget.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
    end
    if self.OwnerController and BtnInfo.JumpID and Widget.Btn_Click then
      self.OwnerController:TryFocusPendingJump(BtnInfo.JumpID, Widget.Btn_Click)
    end
    if self.BackIndex and self.BackIndex == Index then
      if self.OwnerController then
        self.OwnerController:UpdataSelectedItem()
      end
      self.BackIndex = nil
    end
  elseif Widget.WBPSetDisableNotHit then
    Widget:WBPSetDisableNotHit(true)
    if Widget.Btn_Click then
      Widget.Btn_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MainMenu_CoreFuncList:OnCustomViewEntryReleased(_, Index, Widget)
  Index = Index + 1
  if self.BtnOnClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnOnClicked[Index])
    self.BtnOnClicked[Index] = nil
  end
end

function c_UMG_MainMenu_CoreFuncList:OnClickedBtn(_, Index)
  local BtnInfo = self.MenuBtnInfos[Index]
  if not BtnInfo then
    return
  end
  if BtnInfo.JumpID and _SP.SystemFunctionController:IsSystemJumpUnlock(BtnInfo.JumpID) then
    if self.OwnerController and BtnInfo.FucKey then
      local ok, result = pcall(self.OwnerController[BtnInfo.FucKey], self.OwnerController)
      if not ok then
        _SP.Logger.LogError("c_UMG_MainMenu_CoreFuncList:OnClickedBtn \233\162\157\229\164\150\230\150\185\230\179\149\229\135\186\233\148\153 JumpID:" .. tostring(BtnInfo.JumpID))
        _SP.Logger.LogError(tostring(result))
      end
    end
    self:ReportButtonClick(BtnInfo.JumpID)
    self.ParentSubModule:SetReturnTargetID(BtnInfo.JumpID)
    _SP.SystemFunctionController:ExecuteSystemJump(BtnInfo.JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
    return
  end
end

function c_UMG_MainMenu_CoreFuncList:TryGetBtnWidgetByIndex(Index)
  if not self.BtnList then
    return nil
  end
  local Widget = self.BtnList[Index]
  if Widget and Widget.Btn_Click then
    return Widget.Btn_Click
  end
  return Widget
end

function c_UMG_MainMenu_CoreFuncList:GetBtnWidgetByIndex(Index)
  if self.BtnList and self.BtnList[Index] then
    return self.BtnList[Index]
  end
  self.BackIndex = Index
  return nil
end

function c_UMG_MainMenu_CoreFuncList:RegisterRedDotWidgetToRedDotModule(RedDotConfigType, Widget)
  if not Widget.RedDot then
    return
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    if self.RedDotWidgetRegisterIDList == nil then
      self.RedDotWidgetRegisterIDList = {}
    end
    self.RedDotWidgetRegisterIDList[#self.RedDotWidgetRegisterIDList + 1] = RedDotUIModule:RegisterRedDotWidget(RedDotConfigType, Widget.RedDot)
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    if RedDotConfigType == RedDotClientConfigType.MainMenu_Bag then
      self.RedDotWidgetRegisterIDList[#self.RedDotWidgetRegisterIDList + 1] = RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.MainMenu_Bag_Time, Widget.RedDot)
    end
  end
end

function c_UMG_MainMenu_CoreFuncList:UnRegisterAllRedDotWidget()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  if self.RedDotWidgetRegisterIDList then
    for i = 1, #self.RedDotWidgetRegisterIDList do
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotWidgetRegisterIDList[i])
    end
  end
  self.RedDotWidgetRegisterIDList = {}
end

function c_UMG_MainMenu_CoreFuncList:GetPartialInfo(BtnInfos)
  local PageBtnTypeList = {}
  if BtnInfos then
    for k, v in pairs(BtnInfos) do
      if v.hasDoubleIcon then
        table.insert(PageBtnTypeList, v.hasDoubleIcon)
      else
        table.insert(PageBtnTypeList, 0)
      end
    end
  end
  return PageBtnTypeList
end

function c_UMG_MainMenu_CoreFuncList:OnLoadImageIcon(Texture, ImgWidget)
  if Texture and ImgWidget then
    ImgWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_MainMenu_CoreFuncList:ReportButtonClick(Name)
  if self.QuickWheelModule then
    local helper = self.QuickWheelModule:GetMenu_TrackHelper()
    if helper then
      local redDotID = self.ParentSubModule:GetRedDotIDByJumpID(Name)
      helper:ReportButtonClick(Name, redDotID)
    end
  end
end

function c_UMG_MainMenu_CoreFuncList:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

return c_UMG_MainMenu_CoreFuncList
