local c_UMG_WP_CreatureBuild = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_CreatureBuild:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Creature_Text_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Creature_Text_Level = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Creature_Text_SkillTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Creature_Text_SkillDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Creature_Vis_Type3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Creature_Color_Main = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Creature_Text_Type_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Creature_Text_Type_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Creature_Text_Type_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Creature_Vis_Slot_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Creature_Color_4 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Creature_Color_1 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Creature_Color_2 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Creature_Color_3 = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Creature_Vis_Detail = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Creature_Vis_Empty = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Creature_Color_Name = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Creature_Vis_Type2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Creature_Vis_Slot4_Quality = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Creature_Vis_Slot1_Quality = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Creature_Vis_Slot3_Quality = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Creature_Vis_Slot2_Quality = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Creature_Bool_Slot_4 = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Creature_Bool_Slot_1 = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Creature_Bool_Slot_2 = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Creature_Bool_Slot_3 = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Creature_Text_Empty = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WPCreatureStaticClass = require("Module/MainModule_WantedPoster/SM_WP_WantedPosterCreatureBuild/Utility/WPCreatureReader")
  self.CreatureUISystem = self.ParentSubModule.SubSystems.CreatrueBuildUISystem
  self.OutsideAttributeDataClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeData")
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  self.GameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if self.GameplayModule then
    self.GameplaySystem = self.GameplayModule:GetSubModuleSystem("WantedPosterGameplaySystem")
    if self.GameplaySystem then
      self.EntryID = self.GameplaySystem:GetWantedUID()
    end
  end
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.UniFallViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Poperty.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self:InitData()
  self:InitLayout()
  self:InitSlot()
  self:ChangeSelect(1, false)
end

function c_UMG_WP_CreatureBuild:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewHandle)
  self.WidgetBP.List_Poperty:ClearItems()
end

function c_UMG_WP_CreatureBuild:InitData()
  self.SlotNum = self.CreatureUISystem:GetSlotNum()
  self.CreatureList = self.CreatureUISystem:GetCreatureList()
  self.CreatureNum = #self.CreatureList
  self.SelectIndex = -1
  self:BindBtnInputHandles()
end

function c_UMG_WP_CreatureBuild:InitLayout()
  local PositionConfig = {
    [3] = {
      Slots = {
        {
          slot = "Slot_1",
          pos = _SP.BaseType.FVector2D:new(40, 140)
        },
        {
          slot = "Slot_2",
          pos = _SP.BaseType.FVector2D:new(-90, 480)
        },
        {
          slot = "Slot_3",
          pos = _SP.BaseType.FVector2D:new(13, 844)
        }
      },
      Visibility = UE.ESlateVisibility.Collapsed
    },
    [4] = {
      Slots = {
        {
          slot = "Slot_1",
          pos = _SP.BaseType.FVector2D:new(90, 60)
        },
        {
          slot = "Slot_2",
          pos = _SP.BaseType.FVector2D:new(-70, 292)
        },
        {
          slot = "Slot_3",
          pos = _SP.BaseType.FVector2D:new(-60, 574)
        },
        {
          slot = "Slot_4",
          pos = _SP.BaseType.FVector2D:new(70, 820)
        }
      },
      Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    }
  }
  local Config = PositionConfig[self.SlotNum]
  if not Config then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Bionic_Examine_View: InitLayout() SlotNum is Warning")
    return
  end
  for _, slotInfo in ipairs(Config.Slots) do
    local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP[slotInfo.slot])
    slot:SetPosition(_SP.TypeConversion.toUEVector2D(slotInfo.pos))
  end
  local bIsFour = 4 == self.SlotNum
  self.WidgetBP:InitAngle(bIsFour)
  self:SetWidgetLuaBindingValue("Creature_Vis_Slot_4", Config.Visibility)
  if 0 == self.CreatureNum then
    self:SetWidgetLuaBindingValue("Creature_Vis_Detail", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Creature_Vis_Empty", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Creature_Vis_Detail", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Creature_Vis_Empty", UE.ESlateVisibility.Collapsed)
  end
  self:SetWidgetLuaBindingLocalizedText("Creature_Text_Empty", 1910000108)
end

function c_UMG_WP_CreatureBuild:ChangeSelect(Index, bPlayAudio)
  if self.SelectIndex == Index then
    return
  end
  if bPlayAudio then
  end
  if self.SelectIndex > 0 then
    local OldSelectName = "Slot_" .. tostring(self.SelectIndex)
    local OldWidget = self.WidgetBP[OldSelectName]
    if OldWidget then
      OldWidget.Img_Preasd:SetVisibility(UE.ESlateVisibility.Collapsed)
      OldWidget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:PlayAnimation("Change_In")
  end
  self.WidgetBP:BeginRotator(Index - 1)
  self.SelectIndex = Index
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if self.CreatureNum > 0 then
    self:UpdateDetailPanel()
    local NewSelectName = "Slot_" .. tostring(Index)
    local NewWidget = self.WidgetBP[NewSelectName]
    if NewWidget then
      if 2 == DeviceType then
        NewWidget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        NewWidget.Img_Preasd:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      NewWidget:PlayAnimation(NewWidget.Select_In)
    end
  end
  local IDs = self.CreatureList[self.SelectIndex]
  if nil == IDs then
    self.HasHyperLink = false
    self:UpdateOperation()
    return
  end
  local CreatureInfo = self.WPCreatureStaticClass.GetCreatureConfig(IDs.CreatureID)
  if CreatureInfo and CreatureInfo.HyperLinkTbl and #CreatureInfo.HyperLinkTbl > 0 then
    self.HasHyperLink = true
  else
    self.HasHyperLink = false
  end
  self:UpdateOperation()
end

function c_UMG_WP_CreatureBuild:UpdateDetailPanel()
  local IDs = self.CreatureList[self.SelectIndex]
  local CreatureInfo = self.WPCreatureStaticClass.GetCreatureConfig(IDs.CreatureID, self.EntryID)
  self:SetWidgetLuaBindingLocalizedText("Creature_Text_Name", CreatureInfo.Name)
  self:SetWidgetLuaBindingLocalizedText("Creature_Text_SkillTitle", CreatureInfo.SkillName)
  self:SetWidgetLuaBindingValue("Creature_Text_SkillDesc", CreatureInfo.SkillDescText)
  local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(CreatureInfo.Level)
  self:SetWidgetLuaBindingValue("Creature_Text_Level", LevelText)
  local LinearColor, LinearColor_Bg, LinearColor_Slot, LinearColor_Name = self.WPCreatureStaticClass.GetCreatureColor(CreatureInfo.Quality)
  self:SetWidgetLuaBindingValue("Creature_Color_Name", LinearColor_Name)
  self:SetWidgetLuaBindingValue("Creature_Color_Main", LinearColor)
  self:SetWidgetLuaBindingValue("Creature_Vis_Type3", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Creature_Vis_Type2", UE.ESlateVisibility.Collapsed)
  local Len = #CreatureInfo.Label
  if Len > 1 then
    for i = 2, Len do
      local VMVisName = "Creature_Vis_Type" .. tostring(i)
      local VMTextName = "Creature_Text_Type_" .. tostring(i)
      self:SetWidgetLuaBindingValue(VMVisName, UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText(VMTextName, CreatureInfo.Label[i])
    end
  end
  self.IconLoad:LoadIcon(CreatureInfo.IconPath_L, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
  local AttributeList = self.WPCreatureStaticClass.GetAttributeList(IDs.CreatureID, IDs.CreatureUniqID, self.OutsideAttributeModule, self.OutsideAttributeDataClass)
  self.WidgetBP.List_Poperty:BP_SetListItems(#AttributeList or 0)
end

function c_UMG_WP_CreatureBuild:InitSlot()
  for i = 1, self.SlotNum do
    local VMTypeName = "Creature_Vis_Slot" .. tostring(i) .. "_Quality"
    local VMEableName = "Creature_Bool_Slot_" .. tostring(i)
    if i <= self.CreatureNum then
      self:SetWidgetLuaBindingValue(VMTypeName, UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(VMEableName, true)
      local IconWidgetName = "Slot_" .. tostring(i)
      local IDs = self.CreatureList[i]
      local CreatureInfo = self.WPCreatureStaticClass.GetCreatureConfig(IDs.CreatureID)
      self.IconLoad:LoadIcon(CreatureInfo.IconPath_M, self, self.OnLoadIcon, self.WidgetBP[IconWidgetName].Img_Icon)
      local VMColorText = "Creature_Color_" .. tostring(i)
      local LinearColor, LinearColor_Bg, LinearColor_Slot = self.WPCreatureStaticClass.GetCreatureColor(CreatureInfo.Quality)
      self:SetWidgetLuaBindingValue(VMColorText, LinearColor)
    else
      self:SetWidgetLuaBindingValue(VMTypeName, UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(VMEableName, false)
    end
  end
end

function c_UMG_WP_CreatureBuild:OnEntryInitialized(DelegateID, Index, Widget)
  local IDs = self.CreatureList[self.SelectIndex]
  local AttributeList = self.WPCreatureStaticClass.GetAttributeList(IDs.CreatureID, IDs.CreatureUniqID, self.OutsideAttributeModule, self.OutsideAttributeDataClass)
  local AttrEntry = AttributeList[Index + 1]
  local AttrName = _SP.MultiLanguageManager:GetLanguageTransData(AttrEntry.Name)
  Widget.Text_Name:SetText(AttrName)
  Widget.Text_Number:SetText(AttrEntry.Value)
end

function c_UMG_WP_CreatureBuild:OnShow()
  self.HyperLinkHandle = _SP.DelegateEntry:RegisterCPPDelegate_String(self.WidgetBP.RichTxt_Message.OnHyperLinkClicked, self, self.OnLinkStart)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.HasHyperLink = false
  self:AddOperation()
  _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Slot_1, nil, true)
end

function c_UMG_WP_CreatureBuild:OnHidden()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HyperLinkHandle)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self:RemoveOperation()
end

function c_UMG_WP_CreatureBuild:OnLinkStart(DelegateID, HyperLinkContent)
  local AnnotationId = tonumber(HyperLinkContent)
  if AnnotationId and AnnotationId > 0 then
    local Params = {}
    Params[#Params + 1] = {ID = AnnotationId}
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false, {
      "WantedPoster_ViewBuildEntry"
    })
    return
  end
  local IDs = self.CreatureList[self.SelectIndex]
  local CreatureInfo = self.WPCreatureStaticClass.GetCreatureConfig(IDs.CreatureID)
  if CreatureInfo and CreatureInfo.HyperLinkTbl and #CreatureInfo.HyperLinkTbl > 0 then
    local Temp = {}
    for k, Id in pairs(CreatureInfo.HyperLinkTbl) do
      local Info = {ID = Id}
      Temp[#Temp + 1] = Info
    end
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Temp, false, {
      "WantedPoster_ViewBuildEntry"
    })
  end
end

function c_UMG_WP_CreatureBuild:OnLoadIcon(Texture, Widget)
  if not Texture then
    return
  end
  if Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_WP_CreatureBuild:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    _SP.UIManager:ResetCurrentNavigationView()
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Slot_1, nil)
    for i = 1, 4 do
      local SlotName = "Slot_" .. tostring(i)
      self.WidgetBP[SlotName].Img_Preasd:SetVisibility(UE.ESlateVisibility.Collapsed)
      if i == self.SelectIndex then
        self.WidgetBP[SlotName].Overlay_Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self.WidgetBP[SlotName].Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  else
    for i = 1, 4 do
      local SlotName = "Slot_" .. tostring(i)
      self.WidgetBP[SlotName].Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
      if i == self.SelectIndex then
        self.WidgetBP[SlotName].Img_Preasd:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self.WidgetBP[SlotName].Img_Preasd:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_WP_CreatureBuild:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up then
    self:ChangeSelectType(false)
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Down then
    self:ChangeSelectType(true)
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
    if UIInputEvent.NavInputKey == _SP.UIManager.UIManagerConfig.UINavigationEvent.Up then
      self:ChangeSelectType(false)
      return true
    elseif UIInputEvent.NavInputKey == _SP.UIManager.UIManagerConfig.UINavigationEvent.Down then
      self:ChangeSelectType(true)
      return true
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    if self.HasHyperLink then
      self:OnLinkStart()
    end
    return true
  end
  return false
end

function c_UMG_WP_CreatureBuild:ChangeSelectType(bIsAdd)
  local Delta = bIsAdd and 1 or -1
  local NewIndex = self.SelectIndex + Delta
  if NewIndex < 1 then
    NewIndex = 1
  elseif NewIndex > self.CreatureNum then
    NewIndex = self.CreatureNum
  end
  self:ChangeSelect(NewIndex, true)
end

function c_UMG_WP_CreatureBuild:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_WP_CreatureBuild:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self:UpdateOperation()
end

function c_UMG_WP_CreatureBuild:UpdateOperation()
  local OperationListGamepad = {}
  if self.HasHyperLink then
    OperationListGamepad = {
      {DescID = 1910000164},
      {DescID = 1000012122}
    }
  else
    OperationListGamepad = {
      {DescID = 1000012122}
    }
  end
  if self.OperationController then
    self.OperationController:SetOperationOnGamepad(OperationListGamepad)
  end
end

function c_UMG_WP_CreatureBuild:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_WP_CreatureBuild:BindBtnInputHandles()
  self.BtnState = {
    {Hover = false, Pressed = false},
    {Hover = false, Pressed = false},
    {Hover = false, Pressed = false},
    {Hover = false, Pressed = false}
  }
  for i = 1, 4 do
    self[string.format("Btn_Slot%d_OnClick", i)] = function(self)
      self:HandleBtnClick(i)
    end
    self[string.format("Btn_Slot%d_OnPessed", i)] = function(self)
      self:HandleBtnPessed(i)
    end
    self[string.format("Btn_Slot%d_OnReleased", i)] = function(self)
      self:HandleBtnReleased(i)
    end
    self[string.format("Btn_Slot%d_OnHovered", i)] = function(self)
      self:HandleBtnHover(i)
    end
    self[string.format("Btn_Slot%d_OnUnhovered", i)] = function(self)
      self:HandleBtnUnhover(i)
    end
  end
end

function c_UMG_WP_CreatureBuild:HandleBtnClick(Index)
  self:ChangeSelect(Index, true)
end

function c_UMG_WP_CreatureBuild:HandleBtnPessed(Index)
  if self.SelectIndex == Index then
    return
  end
  local Widget = self.WidgetBP["Slot_" .. tostring(Index)]
  Widget:PlayAnimation(Widget.Pressed)
  self.BtnState[Index].Pressed = true
end

function c_UMG_WP_CreatureBuild:HandleBtnReleased(Index)
  if not self.BtnState[Index].Pressed then
    return
  end
  local Widget = self.WidgetBP["Slot_" .. tostring(Index)]
  if self.BtnState[Index].Hover then
    Widget:PlayAnimation(Widget.Hover)
  else
    Widget:PlayAnimationReverse(Widget.Pressed)
  end
  self.BtnState[Index].Pressed = false
end

function c_UMG_WP_CreatureBuild:HandleBtnHover(Index)
  if self.SelectIndex == Index then
    return
  end
  local Widget = self.WidgetBP["Slot_" .. tostring(Index)]
  Widget:PlayAnimation(Widget.Hover)
  self.BtnState[Index].Hover = true
end

function c_UMG_WP_CreatureBuild:HandleBtnUnhover(Index)
  if not self.BtnState[Index].Hover then
    return
  end
  local Widget = self.WidgetBP["Slot_" .. tostring(Index)]
  if not self.BtnState[Index].Pressed then
    Widget:PlayAnimationReverse(Widget.Hover)
  end
  self.BtnState[Index].Hover = false
end

return c_UMG_WP_CreatureBuild
