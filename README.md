# Ruby2DieFor

Ruby2DieFor is an opinionated extension
of the [Ruby2D](https://github.com/ruby2d/ruby2d) library 
that adds helper methods for common tasks.

For example, instead of manually mapping keybinds to an
object's x and y coordinates, you can use the `implement` method:

```ruby
implement :player_controller, for_object: player
```

Assuming you have some object named `player`.

But if you don't, don't fret — 
you can use the `test_player` method from `TestShapes`:

```ruby
player = TestShapes.player
```

This will give you a square with a player controller (from `implement`).

# Psuedo-snake example

Let's build a psuedo-snake example to show some of the other cool features.

This game won't implement features like dying when touching borders from
the actual snake game.

We'll reuse the player from before.

First, let's define our gem — this is what the player will capture:

```ruby
gem = test_square(size: 25)
```

We'll also want a counter to track the score.
Ruby2DieFor makes this incredibly easy through the Counter class:

```ruby
score = Counter.new to_track: :score
```

Before the update loop, we should also add a small little
guard clause to make sure the gem and player don't spawn on top of eachother.

```ruby
relocate gem, to: :random_location, not_touching: player
```

Now, it's time for the update loop.
We'll check if the player touches the gem, 
and if it does, then we'll move the gem to a random location and bump the score.

```ruby
update do
  if gem.touches? player
    score.bump
    relocate gem, to: :random_location, not_touching: player
  end
end

show
```

There it is! A snake game that is absolutely to die for.

Here's the full code put together:

```ruby
player = TestShapes.player
gem    = test_square(size: 25)
score  = Counter.new to_track: :score

relocate gem, to: :random_location, not_touching: player

update do
  if gem.touches? player
    score.bump
    relocate gem, to: :random_location, not_touching: player
  end
end

show
```

For comparison, here's the equivalent in vanilla Ruby2D:

```ruby
player = Circle.new(x: 320, y: 240, radius: 25, color: 'aqua')
gem    = Square.new(x: 100, y: 100, size: 25, color: 'yellow')
label  = Text.new('Score: 0', x: 10, y: 10, size: 24, color: 'white', z: 1)
score  = 0

on :key_held do |event|
  player.x -= 5 if event.key? :left
  player.x += 5 if event.key? :right
  player.y -= 5 if event.key? :up
  player.y += 5 if event.key? :down
end

update do
  if gem.contains?(player.x, player.y)
    score += 1
    label.content = "Score: #{score}"

    gem.x = rand(Window.width - gem.size)
    gem.y = rand(Window.height - gem.size)
  end
end

show
```