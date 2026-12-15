local c_UMG_BigMonthCard_Point_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_Point_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Dark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Point_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Point_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Point_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Point_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Point_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMonthCard_Point_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Point_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMonthCard_Point_Base:BindEvent_Btn_Point_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Point_Base:BindEvent_Btn_Point_OnClicked Please override this function on Controller")
end

return c_UMG_BigMonthCard_Point_Base
