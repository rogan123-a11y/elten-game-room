# ruby pe_matches.rb MAP LEVEL STRATEGY LIMIT SEED...   Bot against bot, one line per match.
require './lib/power_empires/hosted_match'
P=GameRoomPowerEmpires
map,level,strategy,limit,*seeds=ARGV
P::Commander.prepend(Module.new { define_method(:initialize) { |seat,**o| o[:scripted] ? super(seat,**o) : super(seat,**o,strategy:strategy.to_i) } })
layout=%w[crossroads riverlands highlands].include?(map) ? map.to_sym : map
seeds.each do |seed|
  n=[P::OriginalLayouts::SEATS[map]&.first || 2,2].max
  g=P::HostedMatch.new(match_id:'m',layout:layout,seed:seed.to_i,accounts:%w[A B C D E F G H].first(n),owner:'A',bots:n.times.to_h { |i| [i,level.to_sym] })
  w=g.world; t=Process.clock_gettime(Process::CLOCK_MONOTONIC)
  first=nil
  while !w.outcome && w.tick<limit.to_i
    g.step
    first||=w.tick if (w.tick%20).zero? && w.participant_fates.any?
  end
  puts "RESULT #{map} #{level} s#{strategy} seed #{seed}: #{w.outcome.inspect} @#{w.tick} #{(Process.clock_gettime(Process::CLOCK_MONOTONIC)-t).round}s first out #{first.inspect} fates #{w.participant_fates.inspect}"
  STDOUT.flush
end
