local c_UMG_SkinMysteryBox_Pool_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_Pool_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    GrandPrize_Text_Addition_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GrandPrize_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GrandPrize_RichText_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GrandPrize_Text_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GrandPrize_Panel_Owned_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Pool_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Pool_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Pool_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Pool_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Pool_Base:OnShow Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Pool_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Pool_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Pool_Base:BindEvent_GrandPrize_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Pool_Base:BindEvent_GrandPrize_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Pool_Base:BindEvent_Btn_ShowAll_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Pool_Base:BindEvent_Btn_ShowAll_OnClicked Please override this function on Controller")
end

return c_UMG_SkinMysteryBox_Pool_Base
