local c_UMG_BigMap_ViewEstateDetail_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_ViewEstateDetail_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_ViewEstateDetail_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_ViewEstateDetail_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_ViewEstateDetail_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_ViewEstateDetail_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_ViewEstateDetail_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_ViewEstateDetail_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_ViewEstateDetail_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMap_ViewEstateDetail_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_ViewEstateDetail_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_BigMap_ViewEstateDetail_Base
