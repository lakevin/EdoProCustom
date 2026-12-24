-- Manifest Fusion
local s,id=GetID()
local SET_CRYSTADEL=0x9614
Duel.LoadScript("ReflexxionsAux.lua")
function s.initial_effect(c)
	local params={fusfilter=s.fusfilter,extrafil=s.fextra}
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(Fusion.SummonEffTG(params))
	e1:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
		s.lock(e,tp)
		Fusion.SummonEffOP(params)(e,tp,eg,ep,ev,re,r,rp)
	end)
	c:RegisterEffect(e1)
end
s.listed_series={SET_CRYSTADEL}
function s.fusfilter(c)
	return c:IsManifestMonster()
end
function s.stfilter(c)
	return c:IsFaceup() and c:IsOriginalType(TYPE_MONSTER) and c:IsAbleToGrave()
end
function s.deckcon(e,tp)
	return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
		and not Duel.IsExistingMatchingCard(Card.IsInMainMZone,tp,LOCATION_MZONE,0,1,nil)
end
function s.deckfilter(c)
	return c:IsMonster() and c:IsManifestMonster() and c:IsAbleToGrave()
end
function s.fcheck(tp,sg)
	return sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)<=1
end
function s.fextra(e,tp,mg)
	local g=Duel.GetMatchingGroup(s.stfilter,tp,LOCATION_SZONE,0,nil)
	if s.deckcon(e,tp) then g:Merge(Duel.GetMatchingGroup(s.deckfilter,tp,LOCATION_DECK,0,nil)) end
	return g,s.fcheck
end
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION|TYPE_SYNCHRO)
end
function s.lock(e,tp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
