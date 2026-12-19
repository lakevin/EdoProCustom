--Glyphra Zenithal
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	Glyphra.AddLinkProcedure(c,2)
	local e=Effect.CreateEffect(c)
	e:SetType(EFFECT_TYPE_FIELD)
	e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e:SetRange(LOCATION_MZONE)
	e:SetTargetRange(LOCATION_SZONE,0)
	e:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,Glyphra.SET))
	e:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
	c:RegisterEffect(e)
	Glyphra.AddSummonTrigger(c,id,CATEGORY_TOHAND,s.target,s.operation,true,EFFECT_FLAG_CARD_TARGET)
end
s.listed_series={Glyphra.SET}
function s.filter(c)
	return c:IsSetCard(Glyphra.SET) and c:IsSpellTrap() and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.filter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,LOCATION_GRAVE)
end
function s.operation(e,tp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and s.filter(tc) then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		if tc:IsLocation(LOCATION_HAND) then Duel.ConfirmCards(1-tp,tc) end
	end
end
