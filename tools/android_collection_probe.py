"""Exercise collection actions through real guarded Moto G touch input.

Uses the measured 720x1600 Forage layout, not a fixed ADB address. Never grants
resources or writes saves. Each saved action is compared with its expected
result; an unexpected result stops the route and retains its evidence.
Craft/altar/decor actions require separately observed screen positions. Close
overlays before a pantry-preparation route; no blind overlay dismissal is used.
"""
import argparse
import copy
from datetime import datetime, timezone
import json
from android_device_qa import Device, ROOT


class Route:
    def __init__(self, device, label):
        self.device = device
        if device.screen_size() != (720,1600):
            raise RuntimeError('This observed touch profile requires 720x1600; inspect a new layout first')
        self.catalog = json.loads((ROOT/'content/catalog.json').read_text(encoding='utf-8'))
        self.items = {i['id']:i for i in self.catalog['ingredients']}
        self.output = ROOT/'.tools/android-qa'/(
            datetime.now(timezone.utc).strftime('%Y%m%d-%H%M%S')+'-'+label)
        self.output.mkdir(parents=True)
        self.report = {'scope':'Actual guarded touch input; no save writes or resource grants',
                       'display':[720,1600],'actions':[],'completed':False}
        self.persist()
        self.state = self.read()
        (self.output/'before.json').write_bytes(self.device.save_bytes())

    def read(self):
        data = self.device.save_bytes()
        if data is None: raise RuntimeError('Create a normal saved sanctuary before this route')
        return json.loads(data)

    def persist(self):
        (self.output/'report.json').write_text(json.dumps(self.report,indent=2)+'\n',encoding='utf-8',newline='\n')

    def tap(self,x,y):
        self.device.input('tap',[x,y])

    def capture(self,name):
        self.device.capture(self.output/name)

    def verify(self, expected, action):
        actual = self.read()
        passed = actual == expected
        self.report['actions'].append({'action':action,'passed':passed})
        self.persist()
        if not passed:
            (self.output/'unexpected.json').write_text(json.dumps(actual,indent=2),encoding='utf-8')
            (self.output/'expected.json').write_text(json.dumps(expected,indent=2),encoding='utf-8')
            self.device.capture(self.output/'unexpected.png')
            raise RuntimeError(f'Unexpected saved result after {action}; stopped: {self.output}')
        self.state = actual
        print(action,flush=True)

    def tile(self,index):
        self.tap([91,225,359,493,628][index%5],[250,355,459,564,669,773][index//5])

    def store(self,index):
        ingredient = self.state['board'][index]
        if not ingredient: raise RuntimeError('Cannot store empty tile')
        expected = copy.deepcopy(self.state)
        expected['board'][index] = ''
        expected['inventory'][ingredient] = expected['inventory'].get(ingredient,0)+1
        self.tile(index)
        self.tap(360,1397)
        self.verify(expected,'store '+ingredient)

    def make(self,ingredient,reserved=None):
        reserved = set() if reserved is None else set(reserved)
        for index,item in enumerate(self.state['board']):
            if item == ingredient and index not in reserved: return index
        item = self.items[ingredient]
        if int(item['tier']) == 1:
            if '' not in self.state['board']:
                spare = next((i for i in range(30) if i not in reserved),None)
                if spare is None: raise RuntimeError('No safe spare tile to store')
                self.store(spare)
            index = self.state['board'].index('')
            self.tap({'botanical':140,'fungal':360,'mineral':580}[item['family']],140)
            expected = copy.deepcopy(self.state)
            expected['board'][index] = ingredient
            self.tap(130,1397)
            self.verify(expected,'forage '+ingredient)
            return index
        previous = next(i['id'] for i in self.items.values() if i.get('next') == ingredient)
        left = self.make(previous,reserved)
        right = self.make(previous,reserved|{left})
        expected = copy.deepcopy(self.state)
        expected['board'][left] = ''
        expected['board'][right] = ingredient
        self.tile(left)
        self.tile(right)
        self.verify(expected,'merge '+ingredient)
        return right

    def prepare(self,recipe_id):
        recipe = next(r for r in self.catalog['recipes'] if r['id'] == recipe_id)
        if len(self.state['familiars']) < int(recipe['unlock']):
            raise RuntimeError('Recipe is still locked; progress normally first')
        self.tap(225,1518) # Explicit Forage navigation; caller must close overlays first.
        for ingredient,count in recipe['requirements'].items():
            while self.state['inventory'].get(ingredient,0) < int(count):
                self.store(self.make(ingredient))
        self.capture('prepared-pantry.png')
        self.report['recipe'] = recipe_id
        self.report['completed'] = True
        self.report['final_save'] = 'after.json'
        (self.output/'after.json').write_bytes(self.device.save_bytes())
        self.persist()
        print('Recipe pantry prepared through real input:',self.output,flush=True)

    def finish(self):
        (self.output/'after.json').write_bytes(self.device.save_bytes())
        self.report['completed'] = True
        self.persist()
        print('Verified route:',self.output,flush=True)

    def altar(self,familiar_id,x,y):
        familiar = next(f for f in self.catalog['familiars'] if f['id'] == familiar_id)
        if familiar_id in self.state['familiars'] or self.state['offerings'].get(familiar['offering'],0)<1:
            raise RuntimeError('Target must be undiscovered with its actual offering already prepared')
        if len(self.state['familiars']) < int(familiar['unlock']):
            raise RuntimeError('Target is still locked')
        expected = copy.deepcopy(self.state)
        expected['offerings'][familiar['offering']] -= 1
        expected['familiars'].append(familiar_id)
        expected['new_familiars'].append(familiar_id)
        expected['dust'] += familiar['reward']
        for milestone in self.catalog['milestones']:
            if len(expected['familiars']) >= milestone['count'] and milestone['id'] not in expected['milestones']:
                expected['milestones'].append(milestone['id'])
                expected['dust'] += milestone['reward']
        self.tap(x,y)
        self.verify(expected,'discover '+familiar_id)
        self.capture('discovery.png')
        self.device.foreground()
        self.device.shell('input','keyevent','KEYCODE_BACK')
        self.verify(expected,'close discovery with Back')
        self.finish()

    def brew(self,recipe_id,x,y):
        recipe = next(r for r in self.catalog['recipes'] if r['id'] == recipe_id)
        if len(self.state['familiars']) < recipe['unlock'] or any(
            self.state['inventory'].get(k,0)<n for k,n in recipe['requirements'].items()):
            raise RuntimeError('Recipe ingredients or unlock are missing')
        expected = copy.deepcopy(self.state)
        for ingredient,count in recipe['requirements'].items(): expected['inventory'][ingredient] -= count
        expected['offerings'][recipe_id] = expected['offerings'].get(recipe_id,0)+1
        if recipe_id not in expected['recipes']: expected['recipes'].append(recipe_id)
        self.tap(x,y)
        self.verify(expected,'brew '+recipe_id)
        self.capture('brewed.png')
        self.finish()

    def decorate(self,action,decor_id,point,slot=None):
        decor = next(d for d in self.catalog['decorations'] if d['id'] == decor_id)
        expected = copy.deepcopy(self.state)
        if action == 'buy':
            if decor_id in expected['owned_decor'] or expected['dust'] < decor['price']:
                raise RuntimeError('Purchase is unavailable; no input attempted')
            expected['dust'] -= decor['price']
            expected['owned_decor'].append(decor_id)
        else:
            target = next(s for s in self.catalog['slots'] if s['id'] == slot)
            if decor_id not in expected['owned_decor'] or decor['category'] not in target['categories']:
                raise RuntimeError('Decoration is not owned/compatible with target slot')
            if action == 'remove':
                if expected['placements'].get(slot) != decor_id:
                    raise RuntimeError('Target decoration is not in that slot')
                del expected['placements'][slot]
            else:
                if any(d == decor_id and s != slot for s,d in expected['placements'].items()):
                    raise RuntimeError('Decoration is already placed elsewhere')
                expected['placements'][slot] = decor_id
        self.tap(*point)
        self.verify(expected,action+' '+decor_id+(' '+slot if slot else ''))
        self.capture(action+'.png')
        self.finish()

    def profile(self,familiar_id,x,y):
        # Save assertions establish acknowledgement/persistence. The capture
        # still needs visual review to establish the opened page's identity.
        self.report['expected_profile'] = familiar_id
        self.report['visual_review_required'] = True
        expected = copy.deepcopy(self.state)
        if familiar_id in expected['new_familiars']:
            expected['new_familiars'].remove(familiar_id)
        self.tap(x,y)
        self.verify(expected,'read profile '+familiar_id)
        self.capture('profile.png')
        self.device.foreground()
        self.device.shell('input','keyevent','KEYCODE_BACK')
        self.verify(expected,'close profile with Back')
        self.finish()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--serial')
    parser.add_argument('target')
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--brew',type=int,nargs=2,metavar=('X','Y'),help='Observed brew-button center for the recipe')
    mode.add_argument('--altar',type=int,nargs=2,metavar=('X','Y'),help='Observed altar-button center; target is a familiar ID')
    mode.add_argument('--profile',type=int,nargs=2,metavar=('X','Y'),help='Observed journal read-button center; target is a familiar ID')
    mode.add_argument('--buy',type=int,nargs=2,metavar=('X','Y'),help='Observed purchase-button center; target is a decoration ID')
    mode.add_argument('--place',nargs=3,metavar=('SLOT','X','Y'),help='Compatible slot and observed placement-button center')
    mode.add_argument('--remove',nargs=3,metavar=('SLOT','X','Y'),help='Occupied slot and observed removal-button center')
    args = parser.parse_args()
    section = 'decorations' if args.buy or args.place or args.remove else 'familiars' if args.altar or args.profile else 'recipes'
    if args.target not in {r['id'] for r in json.loads((ROOT/'content/catalog.json').read_text(encoding='utf-8'))[section]}:
        parser.error('Choose an existing catalogue '+section+' ID')
    action = 'buy' if args.buy else 'place' if args.place else 'remove' if args.remove else 'altar' if args.altar else 'profile' if args.profile else 'brew' if args.brew else 'prepare'
    route = Route(Device(args.serial),action+'-'+args.target)
    if args.buy: route.decorate('buy',args.target,args.buy)
    elif args.place or args.remove:
        value = args.place or args.remove
        route.decorate(action,args.target,list(map(int,value[1:])),value[0])
    elif args.altar: route.altar(args.target,*args.altar)
    elif args.profile: route.profile(args.target,*args.profile)
    elif args.brew: route.brew(args.target,*args.brew)
    else: route.prepare(args.target)


if __name__ == '__main__': main()
