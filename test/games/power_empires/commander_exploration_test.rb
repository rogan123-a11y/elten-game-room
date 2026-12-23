# frozen_string_literal: true
require_relative '../../../lib/power_empires/commander'
require_relative '../../support/assertions'
include GameRoomTest::Assertions
include GameRoomPowerEmpires

def recorded(world,**options)
  orders=[]
  seat=Seat.new(world,0)
  seat.define_singleton_method(:order) do |kind,ids,target=nil|
    result=super(kind,ids,target)
    orders << [world.tick,kind,target] if result==:ok
    result
  end
  [Commander.new(seat,**options),orders]
end

# Two islands, one aircraft and no known enemy. Strategies 13 and 14 loaded
# and unloaded the same soldiers at home for ever.
{14=>false,15=>true}.each do |strategy,finds|
  types=%i[plain plain ocean ocean ocean ocean ocean plain plain]
  world=World.new(map:Terrain.new(9,1,types:types,passages:[[0,1],[7,8]]),starts:[0,8],deposits:{},gold:0,wood:0,
    workers:1,seed:4,objective:->(*) {nil})
  world.send(:lent_unit,0,:air_transport,0)
  6.times { world.send(:lent_unit,0,:infantry,0) }
  bot,orders=recorded(world,difficulty: :normal,strategy:strategy)
  5000.times { bot.update; world.step }
  enemies=world.instance_variable_get(:@owned)[1].size
  assert_equal(finds,enemies.zero?,"strategy #{strategy}")
  assert(orders.count { |row| row[1]==:embark }<5) if finds
end

# Siege engines obey the same deadline as every other advanced force.
{easy:1920,normal:1440,hard:960}.each do |level,deadline|
  world=World.new(map:Terrain.new(8,1,types:[:plain]*8,passages:(0...7).map { |i| [i,i+1] }),starts:[0,7],deposits:{},
    gold:0,wood:0,workers:1,seed:4,objective:->(*) {nil})
  world.send(:lent_unit,0,:catapult,0)
  world.send(:create,1,:farm,3)
  2.times { world.send(:lent_unit,0,:infantry,2) }
  bot,orders=recorded(world,difficulty:level)
  (deadline+400).times { bot.update; world.step }
  sieges=orders.select { |row| row[1]==:siege }.map(&:first)
  assert(sieges.empty? || sieges.min>=deadline,"#{level}: #{sieges.first}")
end
puts 'Commander exploration: an empty aircraft finds another island, soldiers board with a destination, sieges wait for their deadline.'
