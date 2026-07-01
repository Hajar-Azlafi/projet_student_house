<?php

namespace App\Http\Controllers;

use App\Models\Group;
use App\Services\GroupService;
use Illuminate\Http\JsonResponse;

class MemberController extends Controller
{
	public function __construct(private readonly GroupService $groupService)
	{
	}

	public function index(Group $group): JsonResponse
	{
		return response()->json($this->groupService->members($group));
	}
}
