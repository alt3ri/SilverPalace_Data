local c_UMG_WeaponInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WeaponInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMGItemGet = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveAttr1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveAttr2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveAttr1Num = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveAttr2Num = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveSkillName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveSkillDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveSkillInfo = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEquip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShowUseMotive = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MotiveAttr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SourceVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CollectionVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LockVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IsUnLockedVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IsLockedVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Decompose_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_AttributeIcon_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_AttrTittle_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_AttrNum_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_AttributeIcon_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_AttrTittle_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_AttrNum_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Button_NewStyle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnHovered Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnPressed Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnReleased()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnReleased Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnUnhovered Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:BindEvent_UMG_BagItem_Lock_Btn_Btn_Lock_OnClicked Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:BindEvent_Button_Short_Decompose_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:BindEvent_Button_Short_Decompose_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WeaponInfo_Base:BindEvent_Button_Decompose_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WeaponInfo_Base:BindEvent_Button_Decompose_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_WeaponInfo_Base
