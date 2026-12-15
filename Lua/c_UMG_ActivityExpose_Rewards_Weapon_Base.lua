local c_UMG_ActivityExpose_Rewards_Weapon_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityExpose_Rewards_Weapon_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_IconWeapon_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Weapon_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ActivityExpose_Rewards_Weapon_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Weapon_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ActivityExpose_Rewards_Weapon_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Weapon_Base:OnShow Please override this function on Controller")
end

function c_UMG_ActivityExpose_Rewards_Weapon_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Weapon_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ActivityExpose_Rewards_Weapon_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Weapon_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_ActivityExpose_Rewards_Weapon_Base
