Los nodos actualizan su costo en cada ronda y lo anuncian a sus vecinos:

```python caption="Selección de relé en cada nodo"
def next_hop(node):
    return min(node.neighbours, key=lambda n: n.cost + n.distance_to_sink)
```
